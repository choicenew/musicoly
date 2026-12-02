import 'package:music_source_protocol/music_source_protocol.dart';

class QQMusicPlaylistDriver implements TrackSourceDriver {
  @override
  String get platformId => MusicPlatformType.qqmusic.id;

  @override
  String get platformName => MusicPlatformType.qqmusic.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    return TrackEntity(
      id: trackId,
      platform: platformId,
      name: 'QQ Music Track $trackId',
      artistNames: ['QQ Music Artist'],
      albumName: 'QQ Music Playlist',
      durationMs: 230000,
    );
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async => 'https://isure.stream.qqmusic.qq.com/C400$trackId.m4a';

  @override
  Future<void> dispose() async {}
}
