import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:tag_editor_protocol/tag_editor_protocol.dart';

/// ID3 / Vorbis 音频标签处理驱动
class Id3TagDriver {
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      try {
        MetadataGod.initialize();
        _initialized = true;
      } catch (e) {
        debugPrint('MetadataGod init error or already initialized: $e');
      }
    }
  }

  /// 读取音频元数据标签
  Future<AudioTagEntity?> readTags(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return null;
    }

    try {
      await _ensureInitialized();
      final metadata = await MetadataGod.readMetadata(file: filePath);

      return AudioTagEntity(
        title: metadata.title ?? file.uri.pathSegments.last.replaceAll(RegExp(r'\.[^.]+$'), ''),
        artist: metadata.artist ?? 'Unknown Artist',
        album: metadata.album ?? 'Unknown Album',
        year: metadata.year ?? 0,
        genre: metadata.genre ?? '',
        trackNumber: metadata.trackNumber,
        discNumber: metadata.discNumber,
        artworkPath: null,
      );
    } catch (e) {
      debugPrint('Error reading tags from $filePath: $e');
      final fileName = file.uri.pathSegments.last.replaceAll(RegExp(r'\.[^.]+$'), '');
      return AudioTagEntity(
        title: fileName,
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        year: 0,
        genre: '',
      );
    }
  }

  /// 写入并持久化保存元数据
  Future<bool> writeTags(String filePath, AudioTagEntity tags) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return false;
    }

    try {
      await _ensureInitialized();
      await MetadataGod.writeMetadata(
        file: filePath,
        metadata: Metadata(
          title: tags.title,
          artist: tags.artist,
          album: tags.album,
          genre: tags.genre,
          year: tags.year > 0 ? tags.year : null,
          trackNumber: tags.trackNumber,
          discNumber: tags.discNumber,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Error writing tags to $filePath: $e');
      return false;
    }
  }
}
