import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class M3uPlaylistDriver implements PlaylistBackupDriver {
  @override
  String get driverId => 'm3u_playlist';

  @override
  String get driverName => 'M3U Playlist Import & Export Driver';

  @override
  String get fileExtension => 'm3u';

  @override
  String encodePlaylist(PlaylistBackupEntity playlist) {
    final buffer = StringBuffer('#EXTM3U\n');
    buffer.writeln('#PLAYLIST:${playlist.name}');
    for (final track in playlist.tracks) {
      final displayArtist = track.artist.trim();
      final displayTitle =
          displayArtist.isNotEmpty ? '$displayArtist - ${track.title}' : track.title;
      buffer.writeln('#EXTINF:${track.durationSeconds},$displayTitle');
      buffer.writeln(track.uri);
    }
    return buffer.toString();
  }

  @override
  PlaylistBackupEntity decodePlaylist(
    String content, {
    String name = 'Imported Playlist',
  }) {
    final lines = content.replaceAll('\r\n', '\n').split('\n');
    final tracks = <PlaylistTrackEntry>[];
    String playlistName = name;
    int pendingDuration = 0;
    String pendingTitle = '';
    String pendingArtist = '';

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#PLAYLIST:')) {
        final parsedName = line.substring('#PLAYLIST:'.length).trim();
        if (parsedName.isNotEmpty) {
          playlistName = parsedName;
        }
        continue;
      }

      if (line.startsWith('#EXTINF:')) {
        final info = line.substring('#EXTINF:'.length);
        final commaIdx = info.indexOf(',');
        if (commaIdx != -1) {
          pendingDuration =
              int.tryParse(info.substring(0, commaIdx).trim()) ?? 0;
          final rawLabel = info.substring(commaIdx + 1).trim();
          final dashIdx = rawLabel.indexOf(' - ');
          if (dashIdx != -1) {
            pendingArtist = rawLabel.substring(0, dashIdx).trim();
            pendingTitle = rawLabel.substring(dashIdx + 3).trim();
          } else {
            pendingArtist = '';
            pendingTitle = rawLabel;
          }
        }
        continue;
      }

      if (line.startsWith('#')) {
        continue;
      }

      final fallbackTitle = line.split('/').last.split('\\').last;
      tracks.add(
        PlaylistTrackEntry(
          title: pendingTitle.isNotEmpty ? pendingTitle : fallbackTitle,
          artist: pendingArtist,
          durationSeconds: pendingDuration < 0 ? 0 : pendingDuration,
          uri: line,
        ),
      );
      pendingDuration = 0;
      pendingTitle = '';
      pendingArtist = '';
    }

    return PlaylistBackupEntity(
      name: playlistName,
      tracks: tracks,
      exportedAt: DateTime.now(),
    );
  }

  @override
  Future<bool> exportPlaylist(
    PlaylistBackupEntity playlist, {
    String? targetFilePath,
  }) async {
    try {
      final File file;
      if (targetFilePath != null && targetFilePath.isNotEmpty) {
        file = File(targetFilePath);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final playlistDir = Directory('${dir.path}/musicoly_playlists');
        if (!await playlistDir.exists()) {
          await playlistDir.create(recursive: true);
        }
        final safeName = playlist.name.replaceAll(RegExp(r'[^\w\-]+'), '_');
        file = File('${playlistDir.path}/$safeName.$fileExtension');
      }

      await file.writeAsString(encodePlaylist(playlist));
      debugPrint('M3uPlaylistDriver: exported playlist to ${file.path}');
      return true;
    } catch (e, st) {
      debugPrint('M3uPlaylistDriver.exportPlaylist error: $e\n$st');
      return false;
    }
  }

  @override
  Future<PlaylistBackupEntity?> importPlaylist({String? sourceFilePath}) async {
    try {
      final File file;
      if (sourceFilePath != null && sourceFilePath.isNotEmpty) {
        file = File(sourceFilePath);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final playlistDir = Directory('${dir.path}/musicoly_playlists');
        if (!await playlistDir.exists()) return null;

        final files = playlistDir
            .listSync()
            .whereType<File>()
            .where((f) =>
                f.path.toLowerCase().endsWith('.m3u') ||
                f.path.toLowerCase().endsWith('.m3u8'))
            .toList();
        if (files.isEmpty) return null;

        files.sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified));
        file = files.first;
      }

      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final baseName = file.uri.pathSegments.last.replaceAll(
        RegExp(r'\.(m3u8?)$', caseSensitive: false),
        '',
      );
      return decodePlaylist(content, name: baseName);
    } catch (e, st) {
      debugPrint('M3uPlaylistDriver.importPlaylist error: $e\n$st');
      return null;
    }
  }
}
