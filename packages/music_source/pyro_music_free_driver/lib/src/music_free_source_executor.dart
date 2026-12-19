import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';
import 'package:pyro_media_mapper/pyro_media_mapper.dart';
import 'package:pyro_media_models/pyro_media_models.dart';

import 'music_free_adapter_module.dart';

/// Standalone [SourceExecutor] for MusicFree CommonJS plugins.
///
/// Combines [JsRuntimeCore] with [MusicFreeAdapterModule] and exposes
/// the standard [SourceExecutor] contract.
class MusicFreeSourceExecutor extends SourceExecutor {
  MusicFreeSourceExecutor({
    this.extraModules = const [],
    JsRuntimeFactory? runtimeFactory,
    MusicFreeAdapterModule? adapterModule,
  })  : _runtimeFactory = runtimeFactory,
        _adapterModule = adapterModule ?? MusicFreeAdapterModule();

  /// Extra [JsBridgeModule] instances registered into every isolated runtime.
  final List<JsBridgeModule> extraModules;

  final JsRuntimeFactory? _runtimeFactory;
  final MusicFreeAdapterModule _adapterModule;

  final Map<String, JsRuntimeCore> _runtimes = <String, JsRuntimeCore>{};
  final Map<String, String> _loadedScripts = <String, String>{};

  /// Returns an active [JsRuntimeCore] for [sourceId] if already initialized.
  JsRuntimeCore? runtimeFor(String sourceId) => _runtimes[sourceId];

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
        } catch (e) {
          debugPrint('[MusicFreeSourceExecutor] Failed to load script "$codeContent": $e');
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
    runtime.registerModule(ConsoleJsModule());
    runtime.registerModule(CryptoJsModule());
    runtime.registerModule(StorageJsModule());
    runtime.registerModule(_adapterModule);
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
          'Failed to evaluate MusicFree plugin "${source.id}": ${evalResult.stringResult}',
        );
      }
    }

    _runtimes[source.id] = runtime;
    return runtime;
  }

  @override
  Future<void> preheatSource(PyroSource source) async {
    await _ensureRuntime(source);
  }

  @override
  Future<List<MediaEntity>> search(
    PyroSource source,
    String query,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    final runtime = await _ensureRuntime(source);
    final searchType = options['type']?.toString() ?? 'music';
    final raw = await _adapterModule.invokePluginMethod(
      runtime,
      'search',
      [query, page, searchType],
    );

    final List<dynamic> items;
    if (raw is List) {
      items = raw;
    } else if (raw is Map) {
      final data = raw['data'] ?? raw['list'] ?? raw['items'];
      items = data is List ? data : const <dynamic>[];
    } else {
      items = const <dynamic>[];
    }

    return items
        .whereType<Map>()
        .map((item) => _mapMusicFreeItemToEntity(item, source))
        .toList(growable: false);
  }

  MediaEntity _mapMusicFreeItemToEntity(Map<dynamic, dynamic> raw, PyroSource source) {
    final map = Map<String, dynamic>.from(
      raw.map((k, v) => MapEntry(k.toString(), v)),
    );
    map['sourceId'] ??= source.id;
    map['type'] ??= source.contentType.isNotEmpty ? source.contentType : 'audio';
    map['coverUrl'] ??= map['artwork'];
    map['author'] ??= map['artist'];
    return MediaEntityMapper.fromMap(map);
  }

  @override
  Future<List<PyroExploreFilter>> getExploreConfig(PyroSource source) async {
    return const <PyroExploreFilter>[];
  }

  @override
  Future<List<MediaEntity>> explore(
    PyroSource source,
    String filterId,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    return const <MediaEntity>[];
  }

  @override
  Future<MediaEntity?> getDetail(
    PyroSource source,
    String id, {
    Map<String, dynamic> options = const {},
  }) async {
    return null;
  }

  /// Disposes all active [JsRuntimeCore] instances managed by this executor.
  Future<void> dispose() async {
    for (final runtime in _runtimes.values) {
      await runtime.dispose();
    }
    _runtimes.clear();
    _loadedScripts.clear();
  }
}
