import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_player_protocol/audio_player_protocol.dart';
import 'package:flutter/foundation.dart';

/// Represents a discovered Musicoly device on the local area network.
@immutable
class LanDevice {
  final String id;
  final String name;
  final String host;
  final int port;
  final DateTime lastSeen;

  const LanDevice({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.lastSeen,
  });

  factory LanDevice.fromJson(Map<String, dynamic> json, {String? fallbackHost}) {
    return LanDevice(
      id: json['id'] as String? ?? '${fallbackHost ?? 'unknown'}:${json['port'] ?? 0}',
      name: json['name'] as String? ?? 'Musicoly Device',
      host: json['host'] as String? ?? fallbackHost ?? '127.0.0.1',
      port: (json['port'] as num?)?.toInt() ?? 8765,
      lastSeen: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
      };
}

/// Local network device discovery & remote playback control driver via HTTP/WebSocket.
class LanConnectDriver implements AudioPlayerDriver {
  static const int defaultDiscoveryPort = 45454;
  static const String _discoveryMagic = 'MUSICOLY_LAN_DISCOVER_V1';

  final String deviceId;
  final String deviceName;

  final _playbackStateController = StreamController<PlaybackStateEntity>.broadcast();
  final _devicesController = StreamController<List<LanDevice>>.broadcast();
  final Map<String, LanDevice> _discoveredDevices = {};

  PlaybackStateEntity _currentState = const PlaybackStateEntity();
  HttpServer? _server;
  RawDatagramSocket? _discoverySocket;
  WebSocket? _remoteSocket;
  HttpClient? _httpClient;
  LanDevice? _connectedDevice;
  final List<WebSocket> _serverClients = [];

  LanConnectDriver({
    String? deviceId,
    this.deviceName = 'Musicoly Player',
  }) : deviceId = deviceId ?? 'musicoly-${DateTime.now().millisecondsSinceEpoch}';

  Stream<List<LanDevice>> get discoveredDevicesStream => _devicesController.stream;
  List<LanDevice> get discoveredDevices => List.unmodifiable(_discoveredDevices.values);
  LanDevice? get connectedDevice => _connectedDevice;
  int? get serverPort => _server?.port;

  @override
  Stream<PlaybackStateEntity> get playbackStateStream => _playbackStateController.stream;

  @override
  Future<void> initialize() async {
    _httpClient ??= HttpClient()..connectionTimeout = const Duration(seconds: 5);
    debugPrint('[LanConnectDriver] Initialized ($deviceName / $deviceId)');
  }

  /// Starts the local HTTP + WebSocket control server for incoming remote commands.
  Future<int> startServer({int port = 0}) async {
    if (_server != null) return _server!.port;
    _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    debugPrint('[LanConnectDriver] Control server listening on port ${_server!.port}');

    _server!.listen((HttpRequest request) async {
      if (request.uri.path == '/ws' && WebSocketTransformer.isUpgradeRequest(request)) {
        final ws = await WebSocketTransformer.upgrade(request);
        _serverClients.add(ws);
        debugPrint('[LanConnectDriver] WebSocket client connected');
        ws.add(jsonEncode({'type': 'state', ..._stateToJson(_currentState)}));
        ws.listen(
          (data) => _handleRemoteCommand(data),
          onDone: () => _serverClients.remove(ws),
          onError: (Object err) {
            debugPrint('[LanConnectDriver] WebSocket client error: $err');
            _serverClients.remove(ws);
          },
        );
        return;
      }

      await _handleHttpRequest(request);
    });

    return _server!.port;
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    try {
      final path = request.uri.path;
      if (request.method == 'GET' && path == '/status') {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({
            'device': {'id': deviceId, 'name': deviceName, 'port': _server?.port},
            'state': _stateToJson(_currentState),
          }));
        await request.response.close();
        return;
      }

      if (request.method == 'POST') {
        final body = await utf8.decoder.bind(request).join();
        final payload = body.isNotEmpty ? jsonDecode(body) as Map<String, dynamic> : <String, dynamic>{};
        switch (path) {
          case '/play':
            final url = payload['url'] as String? ?? '';
            await playUrl(url);
            break;
          case '/pause':
            await pause();
            break;
          case '/resume':
            await resume();
            break;
          case '/stop':
            await stop();
            break;
          case '/seek':
            final ms = (payload['positionMs'] as num?)?.toInt() ?? 0;
            await seek(Duration(milliseconds: ms));
            break;
          case '/volume':
            final vol = (payload['volume'] as num?)?.toDouble() ?? 1.0;
            await setVolume(vol);
            break;
          default:
            request.response.statusCode = HttpStatus.notFound;
            await request.response.close();
            return;
        }
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'ok': true, 'state': _stateToJson(_currentState)}));
        await request.response.close();
        return;
      }

      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
    } catch (e) {
      debugPrint('[LanConnectDriver] HTTP request error: $e');
      request.response.statusCode = HttpStatus.internalServerError;
      await request.response.close();
    }
  }

  void _handleRemoteCommand(dynamic raw) {
    try {
      final map = jsonDecode(raw as String) as Map<String, dynamic>;
      final cmd = map['command'] as String?;
      switch (cmd) {
        case 'play':
          playUrl(map['url'] as String? ?? '');
          break;
        case 'pause':
          pause();
          break;
        case 'resume':
          resume();
          break;
        case 'stop':
          stop();
          break;
        case 'seek':
          seek(Duration(milliseconds: (map['positionMs'] as num?)?.toInt() ?? 0));
          break;
        case 'volume':
          setVolume((map['volume'] as num?)?.toDouble() ?? 1.0);
          break;
        case 'state':
          _updateState(_stateFromJson(map));
          break;
      }
    } catch (e) {
      debugPrint('[LanConnectDriver] Failed to parse remote command: $e');
    }
  }

  /// Broadcasts a UDP discovery probe on the local network and collects responses.
  Future<List<LanDevice>> discoverDevices({
    int discoveryPort = defaultDiscoveryPort,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    try {
      _discoverySocket?.close();
      _discoverySocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _discoverySocket!.broadcastEnabled = true;

      _discoverySocket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _discoverySocket?.receive();
          if (datagram == null) return;
          try {
            final text = utf8.decode(datagram.data);
            final json = jsonDecode(text) as Map<String, dynamic>;
            if (json['magic'] == _discoveryMagic && json['id'] != deviceId) {
              final device = LanDevice.fromJson(json, fallbackHost: datagram.address.address);
              _discoveredDevices[device.id] = device;
              _devicesController.add(discoveredDevices);
            }
          } catch (e) {
            debugPrint('[LanConnectDriver] Ignoring malformed discovery packet: $e');
          }
        }
      });

      final probe = utf8.encode(jsonEncode({
        'magic': _discoveryMagic,
        'type': 'probe',
        'id': deviceId,
        'name': deviceName,
        'port': _server?.port ?? 8765,
      }));
      _discoverySocket!.send(probe, InternetAddress('255.255.255.255'), discoveryPort);
      await Future<void>.delayed(timeout);
    } catch (e) {
      debugPrint('[LanConnectDriver] Discovery error: $e');
    }
    return discoveredDevices;
  }

  /// Connects to a remote [LanDevice] via WebSocket for low-latency playback control.
  Future<void> connectToDevice(LanDevice device) async {
    await disconnectFromDevice();
    final wsUrl = 'ws://${device.host}:${device.port}/ws';
    debugPrint('[LanConnectDriver] Connecting to $wsUrl');
    _remoteSocket = await WebSocket.connect(wsUrl);
    _connectedDevice = device;
    _remoteSocket!.listen(
      (data) => _handleRemoteCommand(data),
      onDone: () {
        debugPrint('[LanConnectDriver] Disconnected from ${device.name}');
        _connectedDevice = null;
      },
      onError: (Object err) {
        debugPrint('[LanConnectDriver] Remote socket error: $err');
      },
    );
  }

  Future<void> disconnectFromDevice() async {
    await _remoteSocket?.close();
    _remoteSocket = null;
    _connectedDevice = null;
  }

  Future<void> _sendCommand(String command, [Map<String, dynamic>? extra]) async {
    final payload = <String, dynamic>{'command': command, ...?extra};
    if (_remoteSocket != null && _remoteSocket!.readyState == WebSocket.open) {
      _remoteSocket!.add(jsonEncode(payload));
      return;
    }

    if (_connectedDevice != null && _httpClient != null) {
      try {
        final uri = Uri.http('${_connectedDevice!.host}:${_connectedDevice!.port}', '/$command');
        final req = await _httpClient!.postUrl(uri);
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(extra ?? <String, dynamic>{}));
        final res = await req.close();
        await res.drain<void>();
      } catch (e) {
        debugPrint('[LanConnectDriver] HTTP fallback failed for $command: $e');
      }
    }
  }

  void _updateState(PlaybackStateEntity next) {
    _currentState = next;
    if (!_playbackStateController.isClosed) {
      _playbackStateController.add(next);
    }
    final encoded = jsonEncode({'type': 'state', ..._stateToJson(next)});
    for (final client in List<WebSocket>.from(_serverClients)) {
      if (client.readyState == WebSocket.open) {
        client.add(encoded);
      }
    }
  }

  Map<String, dynamic> _stateToJson(PlaybackStateEntity state) => {
        'status': state.status.name,
        'positionMs': state.position.inMilliseconds,
        'durationMs': state.duration.inMilliseconds,
        'volume': state.volume,
      };

  PlaybackStateEntity _stateFromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'stopped';
    final status = PlaybackStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => PlaybackStatus.stopped,
    );
    return PlaybackStateEntity(
      status: status,
      position: Duration(milliseconds: (json['positionMs'] as num?)?.toInt() ?? 0),
      duration: Duration(milliseconds: (json['durationMs'] as num?)?.toInt() ?? 0),
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
    );
  }

  @override
  Future<void> playUrl(String url) async {
    debugPrint('[LanConnectDriver] playUrl: $url');
    await _sendCommand('play', {'url': url});
    _updateState(PlaybackStateEntity(
      status: PlaybackStatus.playing,
      position: Duration.zero,
      duration: _currentState.duration,
      volume: _currentState.volume,
    ));
  }

  @override
  Future<void> pause() async {
    debugPrint('[LanConnectDriver] pause');
    await _sendCommand('pause');
    _updateState(PlaybackStateEntity(
      status: PlaybackStatus.paused,
      position: _currentState.position,
      duration: _currentState.duration,
      volume: _currentState.volume,
    ));
  }

  @override
  Future<void> resume() async {
    debugPrint('[LanConnectDriver] resume');
    await _sendCommand('resume');
    _updateState(PlaybackStateEntity(
      status: PlaybackStatus.playing,
      position: _currentState.position,
      duration: _currentState.duration,
      volume: _currentState.volume,
    ));
  }

  @override
  Future<void> stop() async {
    debugPrint('[LanConnectDriver] stop');
    await _sendCommand('stop');
    _updateState(PlaybackStateEntity(
      status: PlaybackStatus.stopped,
      position: Duration.zero,
      duration: _currentState.duration,
      volume: _currentState.volume,
    ));
  }

  @override
  Future<void> seek(Duration position) async {
    debugPrint('[LanConnectDriver] seek: ${position.inMilliseconds}ms');
    await _sendCommand('seek', {'positionMs': position.inMilliseconds});
    _updateState(PlaybackStateEntity(
      status: _currentState.status,
      position: position,
      duration: _currentState.duration,
      volume: _currentState.volume,
    ));
  }

  @override
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    debugPrint('[LanConnectDriver] setVolume: $clamped');
    await _sendCommand('volume', {'volume': clamped});
    _updateState(PlaybackStateEntity(
      status: _currentState.status,
      position: _currentState.position,
      duration: _currentState.duration,
      volume: clamped,
    ));
  }

  @override
  Future<void> dispose() async {
    await disconnectFromDevice();
    _discoverySocket?.close();
    for (final client in _serverClients) {
      await client.close();
    }
    _serverClients.clear();
    await _server?.close(force: true);
    _httpClient?.close(force: true);
    await _playbackStateController.close();
    await _devicesController.close();
    debugPrint('[LanConnectDriver] Disposed');
  }
}
