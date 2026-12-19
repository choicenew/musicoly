import 'dart:async';
import 'dart:io';

import 'package:music_source_protocol/music_source_protocol.dart';

void _debugPrint(String message) {
  // Using stderr.writeln to avoid dart:core print() while keeping pure-Dart compatibility.
  stderr.writeln('[LocalFolderScannerDriver] $message');
}

/// Fast concurrent local folder scanner for audio files with folder blacklisting.
class LocalFolderScannerDriver {
  static const Set<String> supportedExtensions = {
    'flac',
    'mp3',
    'm4a',
    'wav',
    'ogg',
    'opus',
    'alac',
    'ape',
    'dsf',
  };

  static const Set<String> losslessExtensions = {
    'flac',
    'wav',
    'alac',
    'ape',
    'dsf',
  };

  final List<String> blacklistedFolders = [];
  final int maxConcurrency;

  LocalFolderScannerDriver({this.maxConcurrency = 16});

  void addBlacklistFolder(String folderPath) {
    if (!blacklistedFolders.contains(folderPath)) {
      blacklistedFolders.add(folderPath);
    }
  }

  void removeBlacklistFolder(String folderPath) {
    blacklistedFolders.remove(folderPath);
  }

  Future<List<TrackEntity>> scanDirectory(Directory directory) async {
    final tracks = <TrackEntity>[];
    try {
      if (!await directory.exists()) {
        return tracks;
      }

      final candidateFiles = <File>[];
      await for (final entity
          in directory.list(recursive: true, followLinks: false)) {
        if (entity is File && _isAudioFile(entity.path)) {
          if (_isBlacklisted(entity.path)) {
            continue;
          }
          candidateFiles.add(entity);
        }
      }

      // Process files concurrently in bounded batches for fast indexing.
      for (var i = 0; i < candidateFiles.length; i += maxConcurrency) {
        final end = (i + maxConcurrency < candidateFiles.length)
            ? i + maxConcurrency
            : candidateFiles.length;
        final batch = candidateFiles.sublist(i, end);
        final batchResults = await Future.wait(
          batch.map(_indexFile),
        );
        for (final track in batchResults) {
          if (track != null) {
            tracks.add(track);
          }
        }
      }
    } catch (e) {
      _debugPrint('Local folder scan error: $e');
    }
    return tracks;
  }

  bool _isBlacklisted(String path) {
    return blacklistedFolders.any((folder) => path.startsWith(folder));
  }

  bool _isAudioFile(String path) {
    final ext = _extractExtension(path);
    return ext != null && supportedExtensions.contains(ext);
  }

  String? _extractExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == path.length - 1) {
      return null;
    }
    return path.substring(dotIndex + 1).toLowerCase();
  }

  Future<TrackEntity?> _indexFile(File file) async {
    try {
      final stat = await file.stat();
      final fileName = file.uri.pathSegments.isNotEmpty
          ? file.uri.pathSegments.last
          : file.path;
      final ext = _extractExtension(file.path) ?? '';
      final isLossless = losslessExtensions.contains(ext);

      final baseName = ext.isNotEmpty && fileName.length > ext.length + 1
          ? fileName.substring(0, fileName.length - ext.length - 1)
          : fileName;

      String title = baseName;
      String artist = 'Unknown Artist';
      final dashIndex = baseName.indexOf(' - ');
      if (dashIndex > 0 && dashIndex + 3 < baseName.length) {
        artist = baseName.substring(0, dashIndex).trim();
        title = baseName.substring(dashIndex + 3).trim();
      }

      final album = file.parent.uri.pathSegments
          .where((segment) => segment.isNotEmpty)
          .lastOrNull;

      return TrackEntity(
        id: file.path,
        title: title,
        sourceId: 'local_scanner',
        localPath: file.path,
        contentUrl: Uri.file(file.path).toString(),
        creators: {'artist': artist},
        album: album,
        tags: [
          ext,
          if (isLossless) 'lossless',
        ],
        metadata: {
          'extension': ext,
          'isLossless': isLossless,
          'fileSizeBytes': stat.size,
          'modifiedAt': stat.modified.toIso8601String(),
        },
      );
    } catch (e) {
      _debugPrint('Failed to index file ${file.path}: $e');
      return null;
    }
  }
}
