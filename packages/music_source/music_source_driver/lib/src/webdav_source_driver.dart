import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

void _debugPrint(String message) {
  stderr.writeln('[WebDavSourceDriver] $message');
}

/// Zero-server WebDAV audio streaming driver.
class WebDavSourceDriver implements TrackSourceDriver {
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

  final String baseUrl;
  final String? username;
  final String? password;
  final Dio _dio;
  final Map<String, TrackEntity> _trackCache = {};

  WebDavSourceDriver({
    required this.baseUrl,
    this.username,
    this.password,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  String get platformId => 'webdav';

  @override
  String get platformName => 'WebDAV NAS';

  Map<String, String> getAuthHeaders() {
    if (username != null && password != null) {
      final token = base64Encode(utf8.encode('$username:$password'));
      return {'Authorization': 'Basic $token'};
    }
    return const {};
  }

  @override
  Future<void> initialize() async {
    final headers = getAuthHeaders();
    if (headers.isNotEmpty) {
      _dio.options.headers.addAll(headers);
    }
  }

  @override
  Future<bool> isAvailable() async {
    try {
      final response = await _dio.request<dynamic>(
        _normalizeBaseUrl(),
        options: Options(
          method: 'PROPFIND',
          headers: {
            ...getAuthHeaders(),
            'Depth': '0',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final code = response.statusCode ?? 0;
      return code == 200 || code == 207;
    } catch (e) {
      _debugPrint('WebDAV availability check failed: $e');
      return false;
    }
  }

  /// Scans a WebDAV directory (relative to [baseUrl] or absolute) for audio files.
  Future<List<TrackEntity>> listAudioFiles({
    String remotePath = '/',
    bool recursive = true,
  }) async {
    final results = <TrackEntity>[];
    final visited = <String>{};
    await _scanRemoteDirectory(
      _resolveUrl(remotePath),
      recursive: recursive,
      visited: visited,
      results: results,
    );
    return results;
  }

  Future<void> _scanRemoteDirectory(
    String directoryUrl, {
    required bool recursive,
    required Set<String> visited,
    required List<TrackEntity> results,
  }) async {
    final normalized = directoryUrl.endsWith('/')
        ? directoryUrl
        : '$directoryUrl/';
    if (!visited.add(normalized)) {
      return;
    }

    try {
      final response = await _dio.request<String>(
        normalized,
        options: Options(
          method: 'PROPFIND',
          headers: {
            ...getAuthHeaders(),
            'Depth': '1',
            'Content-Type': 'application/xml; charset=utf-8',
          },
          responseType: ResponseType.plain,
        ),
      );

      final body = response.data ?? '';
      final hrefs = _extractHrefs(body);
      final baseUri = Uri.parse(normalized);

      for (final rawHref in hrefs) {
        final resolvedUri = baseUri.resolve(rawHref);
        final resolvedUrl = resolvedUri.toString();

        // Skip the directory itself.
        if (resolvedUrl == normalized ||
            resolvedUrl == normalized.substring(0, normalized.length - 1)) {
          continue;
        }

        if (resolvedUrl.endsWith('/')) {
          if (recursive) {
            await _scanRemoteDirectory(
              resolvedUrl,
              recursive: true,
              visited: visited,
              results: results,
            );
          }
          continue;
        }

        final ext = _extractExtension(resolvedUri.path);
        if (ext != null && supportedExtensions.contains(ext)) {
          final track = _buildTrackEntity(resolvedUri, ext);
          _trackCache[track.id] = track;
          results.add(track);
        }
      }
    } catch (e) {
      _debugPrint('WebDAV PROPFIND error for $normalized: $e');
    }
  }

  List<String> _extractHrefs(String xmlBody) {
    final regex = RegExp(
      r'<(?:[a-zA-Z0-9_-]+:)?href[^>]*>([^<]+)</(?:[a-zA-Z0-9_-]+:)?href>',
      caseSensitive: false,
    );
    return regex
        .allMatches(xmlBody)
        .map((m) => m.group(1)?.trim() ?? '')
        .where((href) => href.isNotEmpty)
        .toList();
  }

  TrackEntity _buildTrackEntity(Uri uri, String ext) {
    final decodedSegments = uri.pathSegments
        .map((s) => Uri.decodeComponent(s))
        .where((s) => s.isNotEmpty)
        .toList();
    final fileName =
        decodedSegments.isNotEmpty ? decodedSegments.last : uri.toString();
    final baseName = fileName.length > ext.length + 1
        ? fileName.substring(0, fileName.length - ext.length - 1)
        : fileName;

    String title = baseName;
    String artist = 'Unknown Artist';
    final dashIndex = baseName.indexOf(' - ');
    if (dashIndex > 0 && dashIndex + 3 < baseName.length) {
      artist = baseName.substring(0, dashIndex).trim();
      title = baseName.substring(dashIndex + 3).trim();
    }

    final album = decodedSegments.length >= 2
        ? decodedSegments[decodedSegments.length - 2]
        : null;
    final isLossless = losslessExtensions.contains(ext);
    final url = uri.toString();

    return TrackEntity(
      id: url,
      title: title,
      sourceId: platformId,
      contentUrl: url,
      creators: {'artist': artist},
      album: album,
      tags: [
        ext,
        if (isLossless) 'lossless',
        'webdav',
      ],
      metadata: {
        'extension': ext,
        'isLossless': isLossless,
        'remoteUrl': url,
      },
    );
  }

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    if (_trackCache.containsKey(trackId)) {
      return _trackCache[trackId];
    }
    final resolved = _resolveUrl(trackId);
    final uri = Uri.parse(resolved);
    final ext = _extractExtension(uri.path);
    if (ext == null || !supportedExtensions.contains(ext)) {
      return null;
    }
    final track = _buildTrackEntity(uri, ext);
    _trackCache[track.id] = track;
    return track;
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async {
    return _resolveUrl(trackId);
  }

  @override
  Future<void> dispose() async {
    _trackCache.clear();
  }

  String _normalizeBaseUrl() {
    return baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
  }

  String _resolveUrl(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    final base = _normalizeBaseUrl();
    final path = pathOrUrl.startsWith('/') ? pathOrUrl : '/$pathOrUrl';
    return '$base$path';
  }

  String? _extractExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == path.length - 1) {
      return null;
    }
    return path.substring(dotIndex + 1).toLowerCase();
  }
}
