import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:lyric_protocol/lyric_protocol.dart';

class LyricHubImpl {
  final LinkedHashMap<String, List<LyricLineEntity>> _cache = LinkedHashMap();
  final int maxCacheSize = 100;
  final List<LyricSourceDriver> _drivers = [];

  void registerDriver(LyricSourceDriver driver) {
    _drivers.add(driver);
  }

  Future<List<LyricLineEntity>> getLyrics(String trackId, {String? trackName, String? artistName}) async {
    if (_cache.containsKey(trackId)) {
      final cached = _cache.remove(trackId)!;
      _cache[trackId] = cached;
      return cached;
    }

    for (var driver in _drivers) {
      try {
        final lines = await driver.fetchLyrics(trackId, trackName: trackName, artistName: artistName);
        if (lines.isNotEmpty) {
          _addToCache(trackId, lines);
          return lines;
        }
      } catch (e) {
        debugPrint('Lyric driver ${driver.providerId} error: $e');
      }
    }
    return [
      const LyricLineEntity(startTime: Duration.zero, text: 'No lyrics available')
    ];
  }

  void _addToCache(String trackId, List<LyricLineEntity> lines) {
    if (_cache.length >= maxCacheSize) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
    _cache[trackId] = lines;
  }
}
