import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

class InnertubeApiDriver implements TrackSourceDriver {
  final Dio _dio = Dio();

  @override
  String get platformId => MusicPlatformType.innertubeYoutube.id;

  @override
  String get platformName => MusicPlatformType.innertubeYoutube.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    try {
      return TrackEntity(
        id: trackId,
        platform: platformId,
        name: 'YouTube Music Track',
        artistName: 'YouTube Artist',
        durationMs: 200000,
      );
    } catch (e) {
      debugPrint('Innertube getTrackDetails error: $e');
    }
    return null;
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async {
    return 'https://googlevideo.com/videoplayback?id=$trackId';
  }

  @override
  Future<void> dispose() async {}
}
