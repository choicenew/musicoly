import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class LocalJsonBackupDriver implements StorageBackupDriver {
  @override
  String get driverId => 'local_json_backup';

  @override
  String get driverName => 'Local JSON Backup & Restore Driver';

  @override
  Future<bool> exportBackup(BackupEntity backup, {String? targetFilePath}) async {
    try {
      File file;
      if (targetFilePath != null && targetFilePath.isNotEmpty) {
        file = File(targetFilePath);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final backupDir = Directory('${dir.path}/musicoly_backups');
        if (!await backupDir.exists()) {
          await backupDir.create(recursive: true);
        }
        final timestamp = backup.exportDate.toIso8601String().replaceAll(':', '-');
        file = File('${backupDir.path}/backup_$timestamp.json');
      }

      final Map<String, dynamic> jsonMap = {
        'version': backup.version,
        'exportDate': backup.exportDate.toIso8601String(),
        'data': backup.data,
      };

      await file.writeAsString(jsonEncode(jsonMap));
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<BackupEntity?> importBackup({String? sourceFilePath}) async {
    try {
      File latestFile;
      if (sourceFilePath != null && sourceFilePath.isNotEmpty) {
        latestFile = File(sourceFilePath);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final backupDir = Directory('${dir.path}/musicoly_backups');
        if (!await backupDir.exists()) return null;

        final files = backupDir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
        if (files.isEmpty) return null;

        files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
        latestFile = files.first;
      }

      if (!await latestFile.exists()) return null;

      final content = await latestFile.readAsString();
      final Map<String, dynamic> jsonMap = jsonDecode(content);

      return BackupEntity(
        version: jsonMap['version'] as String? ?? '1.0.0',
        exportDate: DateTime.parse(jsonMap['exportDate'] as String),
        data: jsonMap['data'] as Map<String, dynamic>? ?? {},
      );
    } catch (e) {
      return null;
    }
  }
}
