import 'package:music_source_protocol/music_source_protocol.dart';
import 'netease_playlist_driver.dart';
import 'qqmusic_playlist_driver.dart';
import 'spotify_playlist_driver.dart';

/// Single-Responsibility Dispatcher strictly delegating to decoupled, dedicated platform drivers.
class MultiPlatformPlaylistDispatcher {
  final NeteasePlaylistDriver neteaseDriver = NeteasePlaylistDriver();
  final QQMusicPlaylistDriver qqDriver = QQMusicPlaylistDriver();
  final SpotifyPlaylistDriver spotifyDriver = SpotifyPlaylistDriver();

  Future<TrackEntity?> resolveTrack(String platform, String trackId) async {
    switch (platform) {
      case 'netease':
        return neteaseDriver.getTrackDetails(trackId);
      case 'qqmusic':
        return qqDriver.getTrackDetails(trackId);
      case 'spotify':
        return spotifyDriver.getTrackDetails(trackId);
      default:
        return null;
    }
  }
}
