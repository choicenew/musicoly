import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';

/// Records a single plugin source that matched an aggregated track result.
class TrackSourceRef {
  final String pluginId;
  final String pluginName;
  final JsPluginEcosystem ecosystem;
  final String? sourceId;
  final Map<String, dynamic> rawTrack;

  const TrackSourceRef({
    required this.pluginId,
    required this.pluginName,
    required this.ecosystem,
    required this.rawTrack,
    this.sourceId,
  });

  Map<String, dynamic> toMap() => <String, dynamic>{
        'pluginId': pluginId,
        'pluginName': pluginName,
        'ecosystem': ecosystem.name,
        if (sourceId != null) 'sourceId': sourceId,
        'rawTrack': rawTrack,
      };
}

/// A deduplicated track result merged across multiple JS plugins.
class AggregatedTrackResult {
  final String fingerprint;
  final String title;
  final String artist;
  final String? album;
  final int? durationSeconds;
  final String? artworkUrl;
  final Map<String, dynamic> primaryTrack;
  final List<TrackSourceRef> sources;

  const AggregatedTrackResult({
    required this.fingerprint,
    required this.title,
    required this.artist,
    required this.primaryTrack,
    required this.sources,
    this.album,
    this.durationSeconds,
    this.artworkUrl,
  });

  /// IDs of all plugins that returned this track, in discovery order.
  List<String> get pluginIds =>
      sources.map((s) => s.pluginId).toList(growable: false);

  TrackSourceRef? sourceForPlugin(String pluginId) {
    for (final s in sources) {
      if (s.pluginId == pluginId) return s;
    }
    return null;
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        ...primaryTrack,
        'fingerprint': fingerprint,
        'title': title,
        'artist': artist,
        if (album != null) 'album': album,
        if (durationSeconds != null) 'durationSeconds': durationSeconds,
        if (artworkUrl != null) 'artworkUrl': artworkUrl,
        'sources': sources.map((s) => s.toMap()).toList(growable: false),
      };
}

/// A playable stream URL resolved with automatic cross-plugin fallback.
class ResolvedStreamResult {
  final String url;
  final String pluginId;
  final String pluginName;
  final Map<String, String> headers;
  final String? format;
  final String? quality;
  final List<String> attemptedPluginIds;
  final dynamic rawResponse;

  const ResolvedStreamResult({
    required this.url,
    required this.pluginId,
    required this.pluginName,
    required this.attemptedPluginIds,
    this.headers = const <String, String>{},
    this.format,
    this.quality,
    this.rawResponse,
  });
}

/// Coordinates multi-plugin parallel search with fingerprint deduplication
/// and automatic stream URL fallback across enabled QuickJS plugins.
class AutoSourceFallbackService {
  AutoSourceFallbackService(this.engine);

  final JsPluginEngineService engine;

  /// Normalizes `artist::title` into a stable deduplication fingerprint.
  static String normalizeFingerprint(String artist, String title) {
    return '${_normalizeToken(artist)}::${_normalizeToken(title)}';
  }

  static String _normalizeToken(String input) {
    var s = input.toLowerCase().trim();
    // Collapse punctuation & separators while preserving letters, digits, and CJK.
    s = s.replaceAll(RegExp(r'[\s\-_·.,!?;:/\\()\[\]{}"\x27`~]+'), ' ');
    s = s.trim();
    return s;
  }

  /// Queries all enabled loaded JS plugins in parallel, deduplicates results by
  /// normalized `artist::title` fingerprint, and preserves source provenance.
  Future<List<AggregatedTrackResult>> aggregatedSearch(
    String query, {
    int page = 1,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <AggregatedTrackResult>[];

    final enabledPlugins =
        engine.plugins.where((p) => p.enabled).toList(growable: false);
    if (enabledPlugins.isEmpty) {
      debugPrint('[AutoSourceFallbackService] aggregatedSearch: no enabled JS plugins');
      return const <AggregatedTrackResult>[];
    }

    debugPrint(
      '[AutoSourceFallbackService] aggregatedSearch("$trimmed", page=$page) across ${enabledPlugins.length} plugin(s)',
    );

    final futures = enabledPlugins.map((plugin) async {
      try {
        final raw = await engine.search(plugin.id, trimmed, page: page);
        final items = _extractTrackList(raw);
        debugPrint(
          '[AutoSourceFallbackService] plugin=${plugin.id} returned ${items.length} item(s)',
        );
        return _PluginSearchBatch(plugin: plugin, items: items);
      } catch (e) {
        debugPrint(
          '[AutoSourceFallbackService] search failed for plugin=${plugin.id}: $e',
        );
        return _PluginSearchBatch(plugin: plugin, items: const <Map<String, dynamic>>[]);
      }
    }).toList(growable: false);

    final batches = await Future.wait(futures);

    final merged = <String, _MutableAggregatedTrack>{};
    for (final batch in batches) {
      for (final rawTrack in batch.items) {
        final title = _extractTitle(rawTrack);
        if (title.isEmpty) continue;
        final artist = _extractArtist(rawTrack);
        final fp = normalizeFingerprint(artist, title);
        final ref = TrackSourceRef(
          pluginId: batch.plugin.id,
          pluginName: batch.plugin.name,
          ecosystem: batch.plugin.ecosystem,
          sourceId: _extractString(rawTrack['id'] ?? rawTrack['songId'] ?? rawTrack['mid']),
          rawTrack: rawTrack,
        );

        final existing = merged[fp];
        if (existing == null) {
          merged[fp] = _MutableAggregatedTrack(
            fingerprint: fp,
            title: title,
            artist: artist,
            album: _extractAlbum(rawTrack),
            durationSeconds: _extractDurationSeconds(rawTrack),
            artworkUrl: _extractArtworkUrl(rawTrack),
            primaryTrack: rawTrack,
            sources: <TrackSourceRef>[ref],
          );
        } else {
          final alreadyHasPlugin = existing.sources.any(
            (s) => s.pluginId == ref.pluginId && s.sourceId == ref.sourceId,
          );
          if (!alreadyHasPlugin) {
            existing.sources.add(ref);
          }
          existing.album ??= _extractAlbum(rawTrack);
          existing.durationSeconds ??= _extractDurationSeconds(rawTrack);
          existing.artworkUrl ??= _extractArtworkUrl(rawTrack);
        }
      }
    }

    final results = merged.values
        .map(
          (m) => AggregatedTrackResult(
            fingerprint: m.fingerprint,
            title: m.title,
            artist: m.artist,
            album: m.album,
            durationSeconds: m.durationSeconds,
            artworkUrl: m.artworkUrl,
            primaryTrack: m.primaryTrack,
            sources: List<TrackSourceRef>.unmodifiable(m.sources),
          ),
        )
        .toList(growable: false);

    debugPrint(
      '[AutoSourceFallbackService] aggregatedSearch merged into ${results.length} unique track(s)',
    );
    return results;
  }

  /// Resolves a playable stream URL, trying [preferredPluginId] first and
  /// automatically falling back across other enabled JS plugins on failure
  /// or empty URL.
  Future<ResolvedStreamResult?> resolveStreamWithFallback(
    dynamic track, {
    String? preferredPluginId,
  }) async {
    final enabledById = <String, LoadedJsPlugin>{
      for (final p in engine.plugins)
        if (p.enabled) p.id: p,
    };
    if (enabledById.isEmpty) {
      debugPrint('[AutoSourceFallbackService] resolveStreamWithFallback: no enabled JS plugins');
      return null;
    }

    final candidates = <String>[];
    void addCandidate(String? id) {
      if (id == null || id.isEmpty) return;
      if (!enabledById.containsKey(id)) return;
      if (!candidates.contains(id)) candidates.add(id);
    }

    // 1. Preferred plugin first.
    addCandidate(preferredPluginId);

    // 2. Plugins that originally returned this track.
    final aggregated = track is AggregatedTrackResult ? track : null;
    if (aggregated != null) {
      for (final src in aggregated.sources) {
        addCandidate(src.pluginId);
      }
    } else if (track is Map) {
      final trackPluginId = track['pluginId']?.toString();
      addCandidate(trackPluginId);
    }

    // 3. Remaining enabled plugins as automatic fallback targets.
    for (final pluginId in enabledById.keys) {
      addCandidate(pluginId);
    }

    final basePayload = _normalizeTrackPayload(track);
    final attempted = <String>[];

    for (var i = 0; i < candidates.length; i++) {
      final pluginId = candidates[i];
      final plugin = enabledById[pluginId]!;
      attempted.add(pluginId);

      final sourceMatch = aggregated?.sourceForPlugin(pluginId);
      final payload = sourceMatch?.rawTrack ?? basePayload;

      if (i > 0) {
        debugPrint(
          '[AutoSourceFallbackService] Falling back to plugin=$pluginId (${plugin.name}) [attempt ${i + 1}/${candidates.length}]',
        );
      } else {
        debugPrint(
          '[AutoSourceFallbackService] Resolving stream via primary plugin=$pluginId (${plugin.name})',
        );
      }

      try {
        final raw = await engine.getStreamUrl(pluginId, payload);
        final parsed = _extractStreamInfo(raw);
        if (parsed != null && parsed.url.isNotEmpty) {
          debugPrint(
            '[AutoSourceFallbackService] Stream resolved by plugin=$pluginId (${plugin.name})',
          );
          return ResolvedStreamResult(
            url: parsed.url,
            pluginId: pluginId,
            pluginName: plugin.name,
            headers: parsed.headers,
            format: parsed.format,
            quality: parsed.quality,
            attemptedPluginIds: List<String>.unmodifiable(attempted),
            rawResponse: raw,
          );
        }
        debugPrint(
          '[AutoSourceFallbackService] plugin=$pluginId returned empty stream URL; trying next source',
        );
      } catch (e) {
        debugPrint(
          '[AutoSourceFallbackService] plugin=$pluginId getStreamUrl error: $e; trying next source',
        );
      }
    }

    debugPrint(
      '[AutoSourceFallbackService] All ${attempted.length} plugin(s) failed to resolve stream: $attempted',
    );
    return null;
  }

  static Map<String, dynamic> _normalizeTrackPayload(dynamic track) {
    if (track is AggregatedTrackResult) {
      return Map<String, dynamic>.from(track.primaryTrack);
    }
    if (track is Map) {
      return Map<String, dynamic>.from(track);
    }
    return <String, dynamic>{'id': track?.toString() ?? ''};
  }

  static List<Map<String, dynamic>> _extractTrackList(dynamic raw) {
    dynamic listCandidate = raw;
    if (raw is Map) {
      listCandidate = raw['tracks'] ??
          raw['items'] ??
          raw['songs'] ??
          raw['list'] ??
          raw['results'] ??
          raw['data'];
      if (listCandidate is Map) {
        listCandidate = listCandidate['tracks'] ??
            listCandidate['items'] ??
            listCandidate['songs'] ??
            listCandidate['list'] ??
            listCandidate['results'];
      }
    }
    if (listCandidate is! List) return const <Map<String, dynamic>>[];

    final out = <Map<String, dynamic>>[];
    for (final item in listCandidate) {
      if (item is Map) {
        out.add(Map<String, dynamic>.from(item));
      }
    }
    return out;
  }

  static String _extractTitle(Map<String, dynamic> m) {
    return _extractString(m['title'] ?? m['name'] ?? m['songName'] ?? m['trackName']) ?? '';
  }

  static String _extractArtist(Map<String, dynamic> m) {
    final direct = _extractString(m['artist'] ?? m['singer'] ?? m['author']);
    if (direct != null && direct.isNotEmpty) return direct;
    final list = m['artists'] ?? m['singers'];
    if (list is List) {
      final names = <String>[];
      for (final item in list) {
        if (item is String && item.trim().isNotEmpty) {
          names.add(item.trim());
        } else if (item is Map) {
          final n = _extractString(item['name'] ?? item['title']);
          if (n != null && n.isNotEmpty) names.add(n);
        }
      }
      if (names.isNotEmpty) return names.join(', ');
    }
    return '';
  }

  static String? _extractAlbum(Map<String, dynamic> m) {
    final direct = m['album'] ?? m['albumName'];
    if (direct is String) return _extractString(direct);
    if (direct is Map) return _extractString(direct['name'] ?? direct['title']);
    return null;
  }

  static int? _extractDurationSeconds(Map<String, dynamic> m) {
    final sec = m['durationSeconds'] ?? m['duration_seconds'];
    if (sec is num && sec > 0) return sec.round();
    final dur = m['duration'] ?? m['dt'];
    if (dur is num && dur > 0) {
      // Heuristic: values > 10000 are likely milliseconds.
      return dur > 10000 ? (dur / 1000).round() : dur.round();
    }
    return null;
  }

  static String? _extractArtworkUrl(Map<String, dynamic> m) {
    return _extractString(
      m['artworkUrl'] ?? m['coverUrl'] ?? m['cover'] ?? m['picUrl'] ?? m['pic'] ?? m['image'],
    );
  }

  static String? _extractString(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static _ParsedStreamInfo? _extractStreamInfo(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) {
      final url = raw.trim();
      return url.isEmpty ? null : _ParsedStreamInfo(url: url);
    }
    if (raw is Map) {
      final nested = raw['data'] is Map ? raw['data'] as Map : null;
      final url = _extractString(
        raw['url'] ??
            raw['streamUrl'] ??
            raw['playUrl'] ??
            raw['src'] ??
            nested?['url'] ??
            nested?['streamUrl'] ??
            nested?['playUrl'],
      );
      if (url == null || url.isEmpty) return null;

      final headers = <String, String>{};
      final rawHeaders = raw['headers'] ?? nested?['headers'];
      if (rawHeaders is Map) {
        rawHeaders.forEach((k, v) {
          if (k != null && v != null) {
            headers[k.toString()] = v.toString();
          }
        });
      }

      return _ParsedStreamInfo(
        url: url,
        headers: headers,
        format: _extractString(raw['format'] ?? nested?['format'] ?? raw['type']),
        quality: _extractString(raw['quality'] ?? nested?['quality'] ?? raw['br']),
      );
    }
    return null;
  }
}

class _PluginSearchBatch {
  const _PluginSearchBatch({
    required this.plugin,
    required this.items,
  });

  final LoadedJsPlugin plugin;
  final List<Map<String, dynamic>> items;
}

class _MutableAggregatedTrack {
  _MutableAggregatedTrack({
    required this.fingerprint,
    required this.title,
    required this.artist,
    required this.primaryTrack,
    required this.sources,
    this.album,
    this.durationSeconds,
    this.artworkUrl,
  });

  final String fingerprint;
  final String title;
  final String artist;
  String? album;
  int? durationSeconds;
  String? artworkUrl;
  final Map<String, dynamic> primaryTrack;
  final List<TrackSourceRef> sources;
}

class _ParsedStreamInfo {
  const _ParsedStreamInfo({
    required this.url,
    this.headers = const <String, String>{},
    this.format,
    this.quality,
  });

  final String url;
  final Map<String, String> headers;
  final String? format;
  final String? quality;
}
