import '../entities/playlist_backup_entity.dart';

abstract class PlaylistBackupDriver {
  String get driverId;
  String get driverName;
  String get fileExtension;

  String encodePlaylist(PlaylistBackupEntity playlist);
  PlaylistBackupEntity decodePlaylist(
    String content, {
    String name = 'Imported Playlist',
  });

  Future<bool> exportPlaylist(
    PlaylistBackupEntity playlist, {
    String? targetFilePath,
  });

  Future<PlaylistBackupEntity?> importPlaylist({
    String? sourceFilePath,
  });
}
