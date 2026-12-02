import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class WebDavBackupDriver implements StorageBackupDriver {
  final String webDavUrl;
  final String username;
  final String password;
  final Dio _dio = Dio();

  WebDavBackupDriver({
    required this.webDavUrl,
    required this.username,
    required this.password,
  });

  @override
  String get driverId => 'webdav_backup';

  @override
  String get driverName => 'WebDAV Private Cloud Backup Driver';

  @override
  Future<bool> exportBackup(BackupEntity backup) async {
    try {
      final payload = jsonEncode({
        'version': backup.version,
        'exportDate': backup.exportDate.toIso8601String(),
        'data': backup.data,
      });

      final credentials = base64Encode(utf8.encode('$username:$password'));
      final response = await _dio.put(
        '$webDavUrl/musicoly_backup.json',
        data: payload,
        options: Options(
          headers: {
            'Authorization': 'Basic $credentials',
            'Content-Type': 'application/json',
          },
        ),
      );

      return response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 204;
    } catch (e) {
      debugPrint('WebDAV export error: $e');
      return false;
    }
  }

  @override
  Future<BackupEntity?> importBackup() async {
    try {
      final credentials = base64Encode(utf8.encode('$username:$password'));
      final response = await _dio.get(
        '$webDavUrl/musicoly_backup.json',
        options: Options(
          headers: {
            'Authorization': 'Basic $credentials',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonMap = response.data is String 
            ? jsonDecode(response.data) 
            : response.data;
        return BackupEntity(
          version: jsonMap['version'] as String? ?? '1.0.0',
          exportDate: DateTime.parse(jsonMap['exportDate'] as String? ?? DateTime.now().toIso8601String()),
          data: jsonMap['data'] as Map<String, dynamic>? ?? {},
        );
      }
    } catch (e) {
      debugPrint('WebDAV import error: $e');
    }
    return null;
  }
}
