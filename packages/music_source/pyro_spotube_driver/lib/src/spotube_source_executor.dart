import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';
import 'package:pyro_media_mapper/pyro_media_mapper.dart';
import 'package:pyro_media_models/pyro_media_models.dart';

import 'spotube_adapter_module.dart';

/// Independent Spotube JS plugin [SourceExecutor].
///
/// Composes [JsRuntimeCore] and [SpotubeAdapterModule] to execute Spotube
/// JavaScript plugins and map results into strongly-typed [MediaEntity] models.
class SpotubeSourceExecutor extends SourceExecutor {
  SpotubeSourceExecutor({
    JsRuntimeFactory? runtimeFactory,
    SpotubeAdapterModule? adapterModule,
  })  : _runtimeFactory = runtimeFactory,
        _adapter = adapterModule ?? SpotubeAdapterModule();

  final JsRuntimeFactory? _runtimeFactory;
  final SpotubeAdapterModule _adapter;
  final Map<String, JsRuntimeCore> _runtimes = <String, JsRuntimeCore>{};

  Future<JsRuntimeCore> _ensureRuntime(PyroSource source) async {
    final existing = _runtimes[source.id];
    if (existing != null && existing.isInitialized) {
      return existing;
    }

    final runtime = JsRuntimeCore(runtimeFactory: _runtimeFactory);
    runtime.registerModule(_adapter);
    await runtime.init();

    if (source.rawDefinition.trim().isNotEmpty) {
      final evalResult = runtime.evaluate(source.rawDefinition);
      if (evalResult.isError) {
        await runtime.dispose();
        throw StateError(
          'Failed to load Spotube script for "${source.id}": ${evalResult.stringResult}',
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
  Future<int> verifySource(PyroSource source) async {
    try {
      await preheatSource(source);
      return 1;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<List<MediaEntity>> search(
    PyroSource source,
    String query,
    int page, {
    Map<String, dynamic> options = const {},
  }) async {
    final runtime = await _ensureRuntime(source);
    final raw = await _adapter.search(runtime, query, page: page);
    return _mapList(raw, source);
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
    final runtime = await _ensureRuntime(source);
    final trackArg = options['track'] ?? <String, dynamic>{'id': id};
    final raw = await _adapter.getStreamUrl(runtime, trackArg);
    if (raw == null) {
      return null;
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      map.putIfAbsent('id', () => id);
      map.putIfAbsent('sourceId', () => source.id);
      map.putIfAbsent('type', () => source.contentType);
      return MediaEntityMapper.fromMap(map);
    }
    if (raw is String && raw.isNotEmpty) {
      return MediaEntityMapper.fromMap(<String, dynamic>{
        'id': id,
        'title': options['title']?.toString() ?? id,
        'contentUrl': raw,
        'sourceId': source.id,
        'type': source.contentType,
      });
    }
    return null;
  }

  /// Disposes all cached [JsRuntimeCore] instances.
  Future<void> dispose() async {
    for (final runtime in _runtimes.values) {
      await runtime.dispose();
    }
    _runtimes.clear();
  }

  List<MediaEntity> _mapList(dynamic raw, PyroSource source) {
    if (raw is! List) {
      return const <MediaEntity>[];
    }
    final entities = <MediaEntity>[];
    for (final item in raw) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        map.putIfAbsent('sourceId', () => source.id);
        map.putIfAbsent('type', () => source.contentType);
        entities.add(MediaEntityMapper.fromMap(map));
      }
    }
    return entities;
  }
}
