import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';
import 'package:pyro_media_mapper/pyro_media_mapper.dart';
import 'package:pyro_media_models/pyro_media_models.dart';

import 'lx_music_adapter_module.dart';

/// Standalone LX Music (洛雪音乐) [SourceExecutor] backed by [JsRuntimeCore]
/// and [LxMusicAdapterModule].
class LxMusicSourceExecutor implements SourceExecutor {
  LxMusicSourceExecutor({
    this.extraModules = const [],
    JsRuntimeFactory? runtimeFactory,
    List<JsBridgeModule> Function()? baseModulesFactory,
    LxMusicAdapterModule Function()? adapterModuleFactory,
  })  : _runtimeFactory = runtimeFactory,
        _baseModulesFactory = baseModulesFactory,
        _adapterModuleFactory = adapterModuleFactory;

  /// External modules injected into every isolated [JsRuntimeCore] instance.
  final List<JsBridgeModule> extraModules;

  final JsRuntimeFactory? _runtimeFactory;
  final List<JsBridgeModule> Function()? _baseModulesFactory;
  final LxMusicAdapterModule Function()? _adapterModuleFactory;

  final Map<String, JsRuntimeCore> _runtimes = {};
  final Map<String, LxMusicAdapterModule> _adapters = {};
  final Map<String, String> _loadedScripts = {};

  /// Returns an active [JsRuntimeCore] for [sourceId] if preheated.
  JsRuntimeCore? runtimeFor(String sourceId) => _runtimes[sourceId];

  /// Returns the [LxMusicAdapterModule] for [sourceId] if preheated.
  LxMusicAdapterModule? adapterFor(String sourceId) => _adapters[sourceId];

  Future<String> _resolveScriptCode(PyroSource source) async {
    final cached = _loadedScripts[source.id];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    var codeContent = source.rawDefinition;
    if (codeContent.isEmpty) {
      return '';
    }

    final looksLikeFilePath = !codeContent.contains('\n') &&
        (codeContent.endsWith('.js') || codeContent.startsWith('assets/'));

    if (looksLikeFilePath) {
      final file = File(codeContent);
      if (file.existsSync()) {
        codeContent = await file.readAsString();
      } else {
        try {
          codeContent = await rootBundle.loadString(codeContent);
        } catch (_) {
          try {
            final cleanPath = codeContent.replaceAll('pyro_magma/', '');
            codeContent = await rootBundle.loadString(cleanPath);
          } catch (e) {
            debugPrint(
              '[LxMusicSourceExecutor] Failed to load script asset "$codeContent": $e',
            );
          }
        }
      }
    }

    if (codeContent.isNotEmpty) {
      _loadedScripts[source.id] = codeContent;
    }
    return codeContent;
  }

  Future<JsRuntimeCore> _ensureRuntime(PyroSource source) async {
    final existing = _runtimes[source.id];
    if (existing != null && existing.isInitialized) {
      return existing;
    }

    final runtime = JsRuntimeCore(runtimeFactory: _runtimeFactory);
    final adapter = _adapterModuleFactory?.call() ?? LxMusicAdapterModule();
    final baseModules = _baseModulesFactory?.call() ??
        [
          ConsoleJsModule(),
          CryptoJsModule(),
          StorageJsModule(),
        ];

    for (final module in baseModules) {
      runtime.registerModule(module);
    }
    runtime.registerModule(adapter);
    for (final module in extraModules) {
      runtime.registerModule(module);
    }

    await runtime.init();

    final scriptContent = await _resolveScriptCode(source);
    if (scriptContent.isNotEmpty) {
      final evalResult = runtime.evaluate(scriptContent);
      if (evalResult.isError) {
        await runtime.dispose();
        throw StateError(
          'Failed to evaluate LX Music plugin "${source.id}": ${evalResult.stringResult}',
        );
      }
    }

    _runtimes[source.id] = runtime;
    _adapters[source.id] = adapter;
    return runtime;
  }

  Future<dynamic> _invoke(
    PyroSource source,
    String functionName,
    List<dynamic> args,
  ) async {
    final runtime = await _ensureRuntime(source);
    final encodedArgs = args.map(jsonEncode).join(', ');
    final callScript = '''
      (async function() {
        var fn = (typeof $functionName === 'function')
          ? $functionName
          : (typeof globalThis !== 'undefined' && typeof globalThis.$functionName === 'function')
            ? globalThis.$functionName
            : null;
        if (!fn) {
          return JSON.stringify(null);
        }
        var res = await fn($encodedArgs);
        return JSON.stringify(res === undefined ? null : res);
      })()
    ''';

    final evalResult = await runtime.evaluateAsync(callScript);
    if (evalResult.isError) {
      throw StateError(
        'LX Music JS execution error [$functionName on ${source.id}]: ${evalResult.stringResult}',
      );
    }

    final raw = evalResult.stringResult.trim();
    if (raw.isEmpty || raw == 'null' || raw == 'undefined') {
      return null;
    }

    try {
      return jsonDecode(raw);
    } catch (_) {
      return raw;
    }
  }

  /// Invokes `lx.on('request', ...)` handlers registered by the LX Music script.
  Future<Map<String, dynamic>> invokeLxRequest(
    PyroSource source,
    Map<String, dynamic> params,
  ) async {
    final runtime = await _ensureRuntime(source);
    final adapter = _adapters[source.id]!;
    return adapter.invokeLxRequest(runtime, params);
  }

  List<Map<String, dynamic>> _toMapList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  @override
  Future<void> preheatSource(PyroSource source) async {
    try {
      await _ensureRuntime(source);
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] preheatSource failed [${source.id}]: $e',
      );
    }
  }

  @override
  Future<List<MediaEntity>> search(
    PyroSource source,
    String query,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    try {
      final result = await _invoke(source, 'search', [query, page, options]);
      return MediaEntityMapper.fromMapList(_toMapList(result));
    } catch (e) {
      debugPrint('[LxMusicSourceExecutor] search failed [${source.id}]: $e');
      return const [];
    }
  }

  @override
  Future<List<PyroExploreFilter>> getExploreConfig(PyroSource source) async {
    try {
      final result = await _invoke(source, 'getExploreConfig', const []);
      return _toMapList(result)
          .map(
            (map) => PyroExploreFilter(
              id: map['id']?.toString() ?? '',
              title: map['title']?.toString() ?? '',
            ),
          )
          .toList();
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] getExploreConfig failed [${source.id}]: $e',
      );
      return const [];
    }
  }

  @override
  Future<List<MediaEntity>> explore(
    PyroSource source,
    String filterId,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    try {
      final result = await _invoke(source, 'explore', [filterId, page, options]);
      return MediaEntityMapper.fromMapList(_toMapList(result));
    } catch (e) {
      debugPrint('[LxMusicSourceExecutor] explore failed [${source.id}]: $e');
      return const [];
    }
  }

  @override
  Future<MediaEntity?> getDetail(
    PyroSource source,
    String id, {
    Map<String, dynamic> options = const {},
  }) async {
    try {
      final result = await _invoke(source, 'getDetail', [id, options]);
      if (result is Map) {
        return MediaEntityMapper.fromMap(Map<String, dynamic>.from(result));
      }
      return null;
    } catch (e) {
      debugPrint('[LxMusicSourceExecutor] getDetail failed [${source.id}]: $e');
      return null;
    }
  }

  @override
  Future<int> verifySource(PyroSource source) async {
    try {
      final result = await _invoke(source, 'verifySource', const []);
      if (result is int) {
        return result;
      }
      if (result is bool) {
        return result ? 1 : 0;
      }
      return 1;
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] verifySource failed [${source.id}]: $e',
      );
      return 0;
    }
  }

  @override
  Future<Map<String, dynamic>?> getAuthorProfile(
    PyroSource source,
    String authorKey, {
    Map<String, dynamic> options = const {},
  }) async {
    try {
      final result =
          await _invoke(source, 'getAuthorProfile', [authorKey, options]);
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      return null;
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] getAuthorProfile failed [${source.id}]: $e',
      );
      return null;
    }
  }

  @override
  Future<List<MediaEntity>> getAuthorWorks(
    PyroSource source,
    String authorKey,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    try {
      final result =
          await _invoke(source, 'getAuthorWorks', [authorKey, page, options]);
      final rawMaps = _toMapList(result);
      if (rawMaps.isNotEmpty) {
        return MediaEntityMapper.fromMapList(rawMaps);
      }
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] getAuthorWorks failed [${source.id}]: $e',
      );
    }
    return search(source, 'author:$authorKey', page, options: options);
  }

  @override
  Future<List<Map<String, dynamic>>> getConfigSchema(PyroSource source) async {
    try {
      final result = await _invoke(source, 'getConfigSchema', const []);
      return _toMapList(result);
    } catch (e) {
      debugPrint(
        '[LxMusicSourceExecutor] getConfigSchema failed [${source.id}]: $e',
      );
      return const [];
    }
  }

  /// Disposes the isolated runtime for [sourceId].
  Future<void> disposeSource(String sourceId) async {
    final runtime = _runtimes.remove(sourceId);
    _adapters.remove(sourceId);
    _loadedScripts.remove(sourceId);
    await runtime?.dispose();
  }

  /// Disposes all managed [JsRuntimeCore] instances.
  Future<void> dispose() async {
    final runtimes = _runtimes.values.toList();
    _runtimes.clear();
    _adapters.clear();
    _loadedScripts.clear();
    for (final runtime in runtimes) {
      await runtime.dispose();
    }
  }
}
