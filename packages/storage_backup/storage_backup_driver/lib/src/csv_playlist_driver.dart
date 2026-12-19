import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class CsvPlaylistDriver implements PlaylistBackupDriver {
  @override
  String get driverId => 'csv_playlist';

  @override
  String get driverName => 'CSV Playlist Import & Export Driver';

  @override
  String get fileExtension => 'csv';

  String _escapeCsv(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  List<String> _parseCsvLine(String line) {
    final fields = <String>[];
    final current = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (inQuotes) {
        if (char == '"') {
          if (i + 1 < line.length && line[i + 1] == '"') {
            current.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          current.write(char);
        }
      } else {
        if (char == '"') {
          inQuotes = true;
        } else if (char == ',') {
          fields.add(current.toString());
          current.clear();
        } else {
          current.write(char);
        }
      }
    }
    fields.add(current.toString());
    return fields;
  }

  @override
  String encodePlaylist(PlaylistBackupEntity playlist) {
    final buffer = StringBuffer('title,artist,album,duration_seconds,uri\n');
    for (final track in playlist.tracks) {
      buffer.writeln([
        _escapeCsv(track.title),
        _escapeCsv(track.artist),
        _escapeCsv(track.album),
        track.durationSeconds.toString(),
        _escapeCsv(track.uri),
      ].join(','));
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

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final cols = _parseCsvLine(line);
      if (i == 0 &&
          cols.isNotEmpty &&
          cols.first.trim().toLowerCase() == 'title') {
        continue;
      }

      final title = cols.isNotEmpty ? cols[0].trim() : '';
      final artist = cols.length > 1 ? cols[1].trim() : '';
      final album = cols.length > 2 ? cols[2].trim() : '';
      final duration =
          cols.length > 3 ? (int.tryParse(cols[3].trim()) ?? 0) : 0;
      final uri = cols.length > 4 ? cols[4].trim() : '';

      if (title.isEmpty && uri.isEmpty) continue;

      tracks.add(
        PlaylistTrackEntry(
          title: title.isNotEmpty ? title : uri.split('/').last,
          artist: artist,
          album: album,
          durationSeconds: duration < 0 ? 0 : duration,
          uri: uri,
        ),
      );
    }

    return PlaylistBackupEntity(
      name: name,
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
      debugPrint('CsvPlaylistDriver: exported playlist to ${file.path}');
      return true;
    } catch (e, st) {
      debugPrint('CsvPlaylistDriver.exportPlaylist error: $e\n$st');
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
            .where((f) => f.path.toLowerCase().endsWith('.csv'))
            .toList();
        if (files.isEmpty) return null;

        files.sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified));
        file = files.first;
      }

      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final baseName = file.uri.pathSegments.last.replaceAll(
        RegExp(r'\.csv$', caseSensitive: false),
        '',
      );
      return decodePlaylist(content, name: baseName);
    } catch (e, st) {
      debugPrint('CsvPlaylistDriver.importPlaylist error: $e\n$st');
      return null;
    }
  }
}
