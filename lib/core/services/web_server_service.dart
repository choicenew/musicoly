import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';

/// 局域网 Web 服务器服务 (Local Web Server Service)
///
/// 内置轻量级 HTTP 服务，支持同局域网内其他设备/浏览器
/// 浏览曲目列表并进行在线音频流播放。
class WebServerService extends BaseService {
  HttpServer? _server;
  int _port = 8080;
  bool _isRunning = false;

  bool get isRunning => _isRunning;
  int get port => _port;
  String? get serverUrl => _server != null ? 'http://${_server!.address.host}:$_port' : null;

  @override
  String get serviceId => 'web_server';

  @override
  String get serviceName => 'Local Web Server Service';

  @override
  String get serviceVersion => '1.0.0';

  @override
  String? get platform => null;

  @override
  Future<void> initialize() async {}

  /// 启动 Web 服务器
  Future<bool> startServer({int port = 8080}) async {
    if (_isRunning) return true;
    _port = port;

    try {
      final router = Router();

      // 1. 曲目列表 JSON API
      router.get('/api/tracks', (Request request) async {
        final isar = GetIt.instance<Isar>();
        final tracks = await isar.trackEntitys.where().limit(100).findAll();

        final trackList = tracks.map((t) => {
          'id': t.trackId,
          'name': t.name,
          'artist': t.artistNames?.join(', ') ?? 'Unknown Artist',
          'album': t.albumName ?? '',
          'durationMs': t.durationMs,
          'streamUrl': '/api/stream/${t.trackId}',
        }).toList();

        return Response.ok(
          jsonEncode({'tracks': trackList}),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      // 2. 音频流播放 API
      router.get('/api/stream/<trackId>', (Request request, String trackId) async {
        final isar = GetIt.instance<Isar>();
        final track = await isar.trackEntitys.filter().trackIdEqualTo(trackId).findFirst();

        if (track == null || track.localPath == null) {
          return Response.notFound('Track file not found');
        }

        final file = File(track.localPath!);
        if (!await file.exists()) {
          return Response.notFound('File does not exist on disk');
        }

        final fileStream = file.openRead();
        final length = await file.length();

        return Response.ok(
          fileStream,
          headers: {
            'content-type': _getContentType(track.localPath!),
            'content-length': length.toString(),
            'accept-ranges': 'bytes',
          },
        );
      });

      // 3. Web 网页播放器首页
      router.get('/', (Request request) {
        const html = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Pyro Music Web Player</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #121212; color: #fff; padding: 20px; }
    h1 { color: #1db954; }
    .track-item { padding: 10px; border-bottom: 1px solid #333; cursor: pointer; display: flex; justify-content: space-between; }
    .track-item:hover { background: #222; }
    audio { width: 100%; position: fixed; bottom: 0; left: 0; }
  </style>
</head>
<body>
  <h1>Pyro Music Web Player</h1>
  <div id="track-list">Loading tracks...</div>
  <audio id="audio-player" controls autoplay></audio>

  <script>
    async function loadTracks() {
      const res = await fetch('/api/tracks');
      const data = await res.json();
      const listEl = document.getElementById('track-list');
      listEl.innerHTML = '';
      data.tracks.forEach(track => {
        const div = document.createElement('div');
        div.className = 'track-item';
        div.innerHTML = '<span>' + track.name + ' - ' + track.artist + '</span><span>' + Math.floor(track.durationMs / 1000) + 's</span>';
        div.onclick = () => {
          const player = document.getElementById('audio-player');
          player.src = track.streamUrl;
          player.play();
        };
        listEl.appendChild(div);
      });
    }
    loadTracks();
  </script>
</body>
</html>
''';
        return Response.ok(html, headers: {'content-type': 'text/html; charset=utf-8'});
      });

      final handler = const Pipeline().addMiddleware(logRequests()).addHandler(router.call);
      _server = await io.serve(handler, InternetAddress.anyIPv4, _port);
      _isRunning = true;
      debugPrint('Pyro Web Server started on port $_port');
      return true;
    } catch (e) {
      debugPrint('Error starting Web Server: $e');
      _isRunning = false;
      return false;
    }
  }

  String _getContentType(String path) {
    if (path.endsWith('.mp3')) return 'audio/mpeg';
    if (path.endsWith('.flac')) return 'audio/flac';
    if (path.endsWith('.m4a') || path.endsWith('.aac')) return 'audio/mp4';
    if (path.endsWith('.ogg') || path.endsWith('.opus')) return 'audio/ogg';
    if (path.endsWith('.wav')) return 'audio/wav';
    return 'application/octet-stream';
  }

  /// 停止 Web 服务器
  Future<void> stopServer() async {
    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
      _isRunning = false;
      debugPrint('Pyro Web Server stopped');
    }
  }

  @override
  Future<void> dispose() async {
    await stopServer();
    await super.dispose();
  }
}
