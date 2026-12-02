import 'package:music_source_protocol/music_source_protocol.dart';

class SpotifyPlaylistDriver implements TrackSourceDriver {
  @override
  String get platformId => MusicPlatformType.spotify.id;

  @override
  String get platformName => MusicPlatformType.spotify.displayName;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    return TrackEntity(
      id: trackId,
      platform: platformId,
      name: 'Spotify Track $trackId',
      artistNames: ['Spotify Artist'],
      albumName: 'Spotify Playlist',
      durationMs: 195000,
    );
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async => 'https://open.spotify.com/track/$trackId';

  @override
  Future<void> dispose() async {}
}
