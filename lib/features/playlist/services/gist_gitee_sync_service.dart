import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 支持的歌单云端代码片段同步服务商
enum GistSyncProvider {
  github,
  gitee,
}

extension GistSyncProviderX on GistSyncProvider {
  String get id => name;

  String get label {
    switch (this) {
      case GistSyncProvider.github:
        return 'GitHub Gist';
      case GistSyncProvider.gitee:
        return 'Gitee 代码片段';
    }
  }

  String get apiBaseUrl {
    switch (this) {
      case GistSyncProvider.github:
        return 'https://api.github.com/gists';
      case GistSyncProvider.gitee:
        return 'https://gitee.com/api/v5/gists';
    }
  }

  String get tokenHint {
    switch (this) {
      case GistSyncProvider.github:
        return '需要包含 gist 权限的 Personal Access Token';
      case GistSyncProvider.gitee:
        return '需要包含 gists 权限的私人令牌 (Private Token)';
    }
  }

  static GistSyncProvider fromId(String? value) {
    if (value == GistSyncProvider.gitee.id) {
      return GistSyncProvider.gitee;
    }
    return GistSyncProvider.github;
  }
}

/// 当前同步配置摘要（不对外暴露明文 Token）
class GistSyncConfig {
  final GistSyncProvider provider;
  final String gistId;
  final bool hasToken;
  final DateTime? lastSyncedAt;

  const GistSyncConfig({
    required this.provider,
    required this.gistId,
    required this.hasToken,
    this.lastSyncedAt,
  });
}

/// 歌单推送或拉取的结果
class GistSyncResult {
  final bool success;
  final GistSyncProvider provider;
  final String? gistId;
  final int playlistCount;
  final String message;
  final DateTime? syncedAt;

  const GistSyncResult({
    required this.success,
    required this.provider,
    this.gistId,
    this.playlistCount = 0,
    required this.message,
    this.syncedAt,
  });
}

/// GitHub Gist / Gitee Gist 歌单云端同步服务
///
/// 通过 REST API 读写 `musicoly_playlists.json`，所有凭据与 Gist ID
/// 均持久化在 `SharedPreferences` 中，日志仅使用 `debugPrint` 且绝不输出 Token。
class GistGiteeSyncService {
  static const String gistFileName = 'musicoly_playlists.json';
  static const String _prefProviderKey = 'musicoly_gist_sync_provider';
  static const String _prefLastPulledKey = 'musicoly_gist_last_pulled_json';
  static const Duration requestTimeout = Duration(seconds: 15);

  final http.Client _client;

  GistGiteeSyncService({http.Client? client})
      : _client = client ?? http.Client();

  String _tokenKey(GistSyncProvider provider) =>
      'musicoly_gist_token_${provider.id}';

  String _gistIdKey(GistSyncProvider provider) =>
      'musicoly_gist_id_${provider.id}';

  String _lastSyncKey(GistSyncProvider provider) =>
      'musicoly_gist_last_sync_${provider.id}';

  /// 读取当前选中的同步服务商
  Future<GistSyncProvider> loadProvider() async {
    final prefs = await SharedPreferences.getInstance();
    return GistSyncProviderX.fromId(prefs.getString(_prefProviderKey));
  }

  /// 保存当前选中的同步服务商
  Future<void> saveProvider(GistSyncProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefProviderKey, provider.id);
  }

  /// 读取指定服务商的凭据配置摘要
  Future<GistSyncConfig> loadConfig({GistSyncProvider? provider}) async {
    final prefs = await SharedPreferences.getInstance();
    final target = provider ??
        GistSyncProviderX.fromId(prefs.getString(_prefProviderKey));
    final token = (prefs.getString(_tokenKey(target)) ?? '').trim();
    final gistId = (prefs.getString(_gistIdKey(target)) ?? '').trim();
    final lastSyncRaw = prefs.getString(_lastSyncKey(target));
    DateTime? lastSyncedAt;
    if (lastSyncRaw != null && lastSyncRaw.isNotEmpty) {
      lastSyncedAt = DateTime.tryParse(lastSyncRaw);
    }
    return GistSyncConfig(
      provider: target,
      gistId: gistId,
      hasToken: token.isNotEmpty,
      lastSyncedAt: lastSyncedAt,
    );
  }

  /// 读取指定服务商保存的 Token（仅内部或配置表单使用）
  Future<String> loadToken(GistSyncProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_tokenKey(provider)) ?? '').trim();
  }

  /// 读取指定服务商保存的 Gist ID
  Future<String> loadGistId(GistSyncProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_gistIdKey(provider)) ?? '').trim();
  }

  /// 持久化保存 Token 与可选的 Gist ID
  Future<void> saveCredentials({
    required GistSyncProvider provider,
    required String token,
    String? gistId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey(provider), token.trim());
    if (gistId != null) {
      await prefs.setString(_gistIdKey(provider), gistId.trim());
    }
    debugPrint('[GistGiteeSyncService] 已更新 ${provider.label} 同步配置');
  }

  /// 清除指定服务商保存的凭据与 Gist ID
  Future<void> clearCredentials(GistSyncProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey(provider));
    await prefs.remove(_gistIdKey(provider));
    await prefs.remove(_lastSyncKey(provider));
    debugPrint('[GistGiteeSyncService] 已清除 ${provider.label} 同步配置');
  }

  /// 推送歌单列表到 GitHub Gist 或 Gitee 代码片段
  ///
  /// 若本地已存在 Gist ID 则执行更新 (PATCH)，否则自动创建新的私有 Gist (POST)。
  Future<GistSyncResult> pushPlaylists(
    List<Map<String, dynamic>> playlists, {
    GistSyncProvider? provider,
    String description = 'Musicoly Playlists Sync',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final target = provider ??
        GistSyncProviderX.fromId(prefs.getString(_prefProviderKey));
    final token = (prefs.getString(_tokenKey(target)) ?? '').trim();
    final existingGistId = (prefs.getString(_gistIdKey(target)) ?? '').trim();

    if (token.isEmpty) {
      return GistSyncResult(
        success: false,
        provider: target,
        gistId: existingGistId.isEmpty ? null : existingGistId,
        message: '请先配置 ${target.label} 访问令牌 (Token)',
      );
    }

    final now = DateTime.now().toUtc();
    final envelope = <String, dynamic>{
      'schema': 'musicoly.library',
      'version': 1,
      'app': 'Musicoly',
      'updatedAt': now.toIso8601String(),
      'count': playlists.length,
      'playlists': playlists,
    };
    final content = const JsonEncoder.withIndent('  ').convert(envelope);

    final isUpdate = existingGistId.isNotEmpty;
    final uri = Uri.parse(
      isUpdate
          ? '${target.apiBaseUrl}/$existingGistId'
          : target.apiBaseUrl,
    );

    final Map<String, String> headers;
    final Map<String, dynamic> body;

    if (target == GistSyncProvider.github) {
      headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'Content-Type': 'application/json; charset=utf-8',
      };
      body = <String, dynamic>{
        'description': description,
        if (!isUpdate) 'public': false,
        'files': <String, dynamic>{
          gistFileName: <String, dynamic>{'content': content},
        },
      };
    } else {
      headers = <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      };
      body = <String, dynamic>{
        'access_token': token,
        'description': description,
        if (!isUpdate) 'public': false,
        'files': <String, dynamic>{
          gistFileName: <String, dynamic>{'content': content},
        },
      };
    }

    try {
      final response = isUpdate
          ? await _client
              .patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(requestTimeout)
          : await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        String? savedId = existingGistId.isEmpty ? null : existingGistId;
        if (decoded is Map<String, dynamic> && decoded['id'] != null) {
          savedId = decoded['id'].toString();
          await prefs.setString(_gistIdKey(target), savedId);
        }
        await prefs.setString(_lastSyncKey(target), now.toIso8601String());
        debugPrint(
          '[GistGiteeSyncService] 推送成功 (${target.label}, ${playlists.length} 个歌单)',
        );
        return GistSyncResult(
          success: true,
          provider: target,
          gistId: savedId,
          playlistCount: playlists.length,
          syncedAt: now,
          message: isUpdate
              ? '已更新 ${target.label}（${playlists.length} 个歌单）'
              : '已创建 ${target.label} 并上传（${playlists.length} 个歌单）',
        );
      }

      debugPrint(
        '[GistGiteeSyncService] 推送失败 (${target.label}): HTTP ${response.statusCode}',
      );
      return GistSyncResult(
        success: false,
        provider: target,
        gistId: existingGistId.isEmpty ? null : existingGistId,
        message: '同步失败（HTTP ${response.statusCode}），请检查 Token 与 Gist ID 权限',
      );
    } on TimeoutException {
      debugPrint('[GistGiteeSyncService] 推送超时 (${target.label})');
      return GistSyncResult(
        success: false,
        provider: target,
        message: '请求超时，请检查网络连接后重试',
      );
    } catch (e) {
      debugPrint('[GistGiteeSyncService] 推送异常 (${target.label}): $e');
      return GistSyncResult(
        success: false,
        provider: target,
        message: '推送失败：$e',
      );
    }
  }

  /// 从 GitHub Gist 或 Gitee 代码片段拉取并解码 `musicoly_playlists.json`
  Future<List<Map<String, dynamic>>> pullPlaylists({
    GistSyncProvider? provider,
    String? gistId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final target = provider ??
        GistSyncProviderX.fromId(prefs.getString(_prefProviderKey));
    final token = (prefs.getString(_tokenKey(target)) ?? '').trim();
    final resolvedGistId = (gistId ?? prefs.getString(_gistIdKey(target)) ?? '')
        .trim();

    if (resolvedGistId.isEmpty) {
      throw StateError('请先配置 ${target.label} 的 Gist ID');
    }

    final Uri uri;
    final Map<String, String> headers;
    if (target == GistSyncProvider.github) {
      uri = Uri.parse('${target.apiBaseUrl}/$resolvedGistId');
      headers = <String, String>{
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };
    } else {
      final baseUri = Uri.parse('${target.apiBaseUrl}/$resolvedGistId');
      uri = token.isNotEmpty
          ? baseUri.replace(queryParameters: <String, String>{
              'access_token': token,
            })
          : baseUri;
      headers = const <String, String>{'Accept': 'application/json'};
    }

    try {
      final response =
          await _client.get(uri, headers: headers).timeout(requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint(
          '[GistGiteeSyncService] 拉取失败 (${target.label}): HTTP ${response.statusCode}',
        );
        throw StateError('拉取失败（HTTP ${response.statusCode}），请检查 Gist ID 或 Token');
      }

      final payload = jsonDecode(response.body);
      if (payload is! Map<String, dynamic>) {
        throw const FormatException('返回的数据格式无效');
      }

      final files = payload['files'];
      if (files is! Map<String, dynamic>) {
        throw const FormatException('Gist 中未包含 files 字段');
      }

      final fileEntry = files[gistFileName];
      if (fileEntry is! Map<String, dynamic>) {
        throw const FormatException('Gist 中未找到 $gistFileName 文件');
      }

      String? rawContent = fileEntry['content'] as String?;
      final truncated = fileEntry['truncated'] == true;
      final rawUrl = fileEntry['raw_url'] as String?;

      if ((rawContent == null || rawContent.isEmpty || truncated) &&
          rawUrl != null &&
          rawUrl.isNotEmpty) {
        final rawResponse = await _client
            .get(Uri.parse(rawUrl))
            .timeout(requestTimeout);
        if (rawResponse.statusCode >= 200 && rawResponse.statusCode < 300) {
          rawContent = rawResponse.body;
        }
      }

      if (rawContent == null || rawContent.trim().isEmpty) {
        return <Map<String, dynamic>>[];
      }

      final playlists = _decodePlaylistsJson(rawContent);
      final now = DateTime.now().toUtc();
      await prefs.setString(_lastSyncKey(target), now.toIso8601String());
      await prefs.setString(_prefLastPulledKey, jsonEncode(playlists));
      if (gistId != null && gistId.trim().isNotEmpty) {
        await prefs.setString(_gistIdKey(target), gistId.trim());
      }

      debugPrint(
        '[GistGiteeSyncService] 拉取成功 (${target.label}, ${playlists.length} 个歌单)',
      );
      return playlists;
    } on TimeoutException {
      debugPrint('[GistGiteeSyncService] 拉取超时 (${target.label})');
      throw StateError('请求超时，请检查网络连接后重试');
    } catch (e) {
      debugPrint('[GistGiteeSyncService] 拉取异常 (${target.label}): $e');
      rethrow;
    }
  }

  List<Map<String, dynamic>> _decodePlaylistsJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    final List<dynamic> list;
    if (decoded is Map<String, dynamic>) {
      final candidate = decoded['playlists'];
      if (candidate is List<dynamic>) {
        list = candidate;
      } else {
        throw const FormatException('JSON 缺少 playlists 数组');
      }
    } else if (decoded is List<dynamic>) {
      list = decoded;
    } else {
      throw const FormatException('无法识别的歌单 JSON 结构');
    }

    return list
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
