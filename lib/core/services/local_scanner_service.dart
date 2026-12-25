import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';
import 'package:get_it/get_it.dart';

class LocalScannerService extends BaseService {
  bool _isScanning = false;
  bool get isScanning => _isScanning;

  final Set<String> _blacklistedFolderNames = {
    'android',
    'telegram',
    'whatsapp',
    'voice',
    'recordings',
    'ringtone',
    'ringtones',
    'notifications',
    'alarms',
  };

  @override
  String get serviceId => 'local_scanner';

  @override
  String get serviceName => 'Local Music Scanner';

  @override
  String get serviceVersion => '1.0.0';

  @override
  String? get platform => null;

  Future<void> deleteTracks(List<String> trackIds) async {
    final isar = GetIt.instance<Isar>();
    await isar.writeTxn(() async {
      for (final id in trackIds) {
        await isar.trackEntitys.filter().trackIdEqualTo(id).deleteAll();
      }
    });
  }

  Future<void> updateMetadata(String trackId, Metadata metadata) async {
    final isar = GetIt.instance<Isar>();
    final track = await isar.trackEntitys.filter().trackIdEqualTo(trackId).findFirst();
    if (track != null && track.localPath != null) {
      await MetadataGod.writeMetadata(file: track.localPath!, metadata: metadata);
      // 同时更新数据库
      await isar.writeTxn(() async {
        track.name = metadata.title ?? track.name;
        track.artistNames = [metadata.artist ?? track.artistNames?.first ?? 'Unknown Artist'];
        track.albumName = metadata.album ?? track.albumName;
        await isar.trackEntitys.put(track);
      });
    }
  }

  @override
  Future<void> initialize() async {}

  Future<void> scan() async {
    if (_isScanning) return;
    _isScanning = true;

    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          debugPrint('Storage permission denied');
          return;
        }
      }

      final List<Directory> scanDirs = [];
      if (Platform.isAndroid) {
        scanDirs.add(Directory('/storage/emulated/0/Music'));
        scanDirs.add(Directory('/storage/emulated/0/Download'));
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
        if (home != null && home.isNotEmpty) {
          scanDirs.add(Directory(p.join(home, 'Music')));
        }
      } else {
        final musicDir = await getExternalStorageDirectory();
        if (musicDir != null) scanDirs.add(musicDir);
      }

      final isar = GetIt.instance<Isar>();

      for (final dir in scanDirs) {
        if (await dir.exists()) {
          await _scanDirectory(dir, isar);
        }
      }
    } catch (e) {
      debugPrint('Scan error: $e');
    } finally {
      _isScanning = false;
    }
  }

  /// Imports dropped or user-selected folder paths and audio files into Isar.
  /// Returns the number of newly scanned tracks.
  Future<int> scanPaths(List<String> paths) async {
    if (_isScanning || paths.isEmpty) return 0;
    _isScanning = true;
    int imported = 0;
    try {
      final isar = GetIt.instance<Isar>();
      final beforeCount = await isar.trackEntitys.count();
      for (final rawPath in paths) {
        final type = FileSystemEntity.typeSync(rawPath);
        if (type == FileSystemEntityType.directory) {
          await _scanDirectory(Directory(rawPath), isar);
        } else if (type == FileSystemEntityType.file) {
          final ext = p.extension(rawPath).toLowerCase();
          if (['.mp3', '.m4a', '.flac', '.wav', '.ogg', '.opus', '.aac', '.wma'].contains(ext)) {
            await _processFile(File(rawPath), isar);
          }
        }
      }
      final afterCount = await isar.trackEntitys.count();
      imported = afterCount - beforeCount;
      debugPrint('[LocalScannerService] Imported $imported tracks from ${paths.length} dropped/selected path(s)');
    } catch (e) {
      debugPrint('[LocalScannerService] scanPaths error: $e');
    } finally {
      _isScanning = false;
    }
    return imported;
  }

  Future<void> _scanDirectory(Directory dir, Isar isar) async {
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        final pathLower = entity.path.toLowerCase();
        
        // 1. 黑名单路径校验
        if (_blacklistedFolderNames.any((folder) => pathLower.contains('/$folder/'))) {
          continue;
        }

        final ext = p.extension(entity.path).toLowerCase();
        if (['.mp3', '.m4a', '.flac', '.wav', '.ogg', '.opus', '.aac'].contains(ext)) {
          await _processFile(entity, isar);
        }
      }
    }
  }

  Future<void> _processFile(File file, Isar isar) async {
    try {
      // 检查是否已经存在
      final existing = await isar.trackEntitys.filter().localPathEqualTo(file.path).findFirst();
      if (existing != null) return;

      final metadata = await MetadataGod.readMetadata(file: file.path);

      // 2. 过滤小于 15 秒的短音频/系统提示音
      final durationMs = metadata.duration?.inMilliseconds ?? 0;
      if (durationMs > 0 && durationMs < 15000) {
        debugPrint('Skipped short audio (${durationMs}ms): ${file.path}');
        return;
      }
      
      final track = TrackEntity()
        ..trackId = 'local_${DateTime.now().microsecondsSinceEpoch}_${file.path.hashCode}'
        ..name = metadata.title ?? p.basenameWithoutExtension(file.path)
        ..artistNames = [metadata.artist ?? 'Unknown Artist']
        ..albumName = metadata.album
        ..durationMs = durationMs
        ..localPath = file.path
        ..imageUrl = null;

      await isar.writeTxn(() async {
        await isar.trackEntitys.put(track);
      });
      
      debugPrint('Scanned: ${track.name}');
    } catch (e) {
      debugPrint('Error processing ${file.path}: $e');
    }
  }
}
