import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

/// Metro & Chora inspired Advanced Local Folder Scanner with Blacklisting
class LocalFolderScannerDriver {
  final List<String> blacklistedFolders = [];

  void addBlacklistFolder(String folderPath) {
    if (!blacklistedFolders.contains(folderPath)) {
      blacklistedFolders.add(folderPath);
    }
  }

  Future<List<TrackEntity>> scanDirectory(Directory directory) async {
    final tracks = <TrackEntity>[];
    try {
      if (!await directory.exists()) return tracks;

      final entities = directory.listSync(recursive: true, followLinks: false);
      for (var entity in entities) {
        if (entity is File && _isAudioFile(entity.path)) {
          // Check blacklist
          if (blacklistedFolders.any((folder) => entity.path.startsWith(folder))) {
            continue;
          }

          try {
            final metadata = await MetadataGod.readMetadata(file: entity.path);
            tracks.add(TrackEntity(
              id: entity.path,
              platform: 'local_scanner',
              name: metadata.title ?? entity.uri.pathSegments.last,
              artistName: metadata.artist ?? 'Unknown Artist',
              albumName: metadata.album,
              durationMs: metadata.duration?.inMilliseconds ?? 0,
            ));
          } catch (e) {
            tracks.add(TrackEntity(
              id: entity.path,
              platform: 'local_scanner',
              name: entity.uri.pathSegments.last,
              artistName: 'Unknown Artist',
              durationMs: 0,
            ));
          }
        }
      }
    } catch (e) {
      debugPrint('Local folder scan error: $e');
    }
    return tracks;
  }

  bool _isAudioFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.flac') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.ogg') ||
        lower.endsWith('.aac');
  }
}
