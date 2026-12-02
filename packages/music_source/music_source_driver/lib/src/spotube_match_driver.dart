import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

class SpotubeMatchDriver implements TrackSourceDriver {
  final Dio _dio = Dio();

  @override
  String get platformId => MusicPlatformType.spotubeMatch.id;

  @override
  String get platformName => MusicPlatformType.spotubeMatch.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    return TrackEntity(
      id: trackId,
      platform: platformId,
      name: 'Spotube Matched Track',
      artistName: 'Spotify Artist',
      albumName: 'Spotify Album',
      durationMs: 210000,
    );
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async {
    return 'https://www.youtube.com/watch?v=$trackId';
  }

  @override
  Future<void> dispose() async {}
}
