import 'package:music_source_protocol/music_source_protocol.dart';

class NeteasePlaylistDriver implements TrackSourceDriver {
  @override
  String get platformId => MusicPlatformType.netease.id;

  @override
  String get platformName => MusicPlatformType.netease.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    return TrackEntity(
      id: trackId,
      platform: platformId,
      name: 'NetEase Playlist Track $trackId',
      artistNames: ['NetEase Artist'],
      albumName: 'NetEase Playlist',
      durationMs: 210000,
    );
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async => 'https://music.163.com/song/media/outer/url?id=$trackId.mp3';

  @override
  Future<void> dispose() async {}
}
