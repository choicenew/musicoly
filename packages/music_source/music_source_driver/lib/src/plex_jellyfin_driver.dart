import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

class PlexJellyfinDriver implements TrackSourceDriver {
  final Dio _dio = Dio();
  final String serverUrl;
  final String accessToken;

  PlexJellyfinDriver({required this.serverUrl, required this.accessToken});

  @override
  String get platformId => MusicPlatformType.plexJellyfin.id;

  @override
  String get platformName => MusicPlatformType.plexJellyfin.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => serverUrl.isNotEmpty;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    try {
      final response = await _dio.get(
        '$serverUrl/Items/$trackId',
        options: Options(headers: {'X-Emby-Token': accessToken}),
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        return TrackEntity(
          id: trackId,
          platform: platformId,
          name: data['Name'] ?? 'Unknown Plex Track',
          artistName: data['Artists']?.isNotEmpty == true ? data['Artists'][0] : 'Unknown Artist',
          albumName: data['Album'],
          durationMs: (data['RunTimeTicks'] != null) ? (data['RunTimeTicks'] ~/ 10000) : 0,
        );
      }
    } catch (e) {
      debugPrint('Plex/Jellyfin getTrackDetails error: $e');
    }
    return null;
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async {
    return '$serverUrl/Audio/$trackId/stream?static=true&api_key=$accessToken';
  }

  @override
  Future<void> dispose() async {}
}
