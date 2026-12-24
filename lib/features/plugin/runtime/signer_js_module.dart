import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

/// Optional callback allowing custom/mock HTTP execution for [SignerJsModule].
typedef SignerHttpHandler = Future<Map<String, dynamic>> Function(
  Uri endpoint,
  Map<String, String> headers,
  String body,
);

/// Pure, neutral, opt-in external request-signing bridge for QuickJS plugins.
///
/// The Musicoly main app contains ZERO third-party signing binaries, platform
/// credentials, or hardcoded endpoints. Plugins that require external request
/// signing may call `globalThis.pyroSigner.isAvailable()` and
/// `globalThis.pyroSigner.sign({ url, method, headers, body, ts_ms })` when a
/// user explicitly supplies an external `POST /sign` compatible endpoint.
class SignerJsModule extends JsBridgeModule {
  SignerJsModule({
    String? endpoint,
    String? token,
    SignerHttpHandler? httpHandler,
    this.timeout = const Duration(seconds: 10),
  })  : _endpoint = _normalizeEndpoint(endpoint),
        _token = (token ?? '').trim().isEmpty ? null : token!.trim(),
        _httpHandler = httpHandler;

  static const String _availChannel = '__pyro_signer_available__';
  static const String _signChannel = '__pyro_signer_sign__';

  String? _endpoint;
  String? _token;
  final SignerHttpHandler? _httpHandler;
  final Duration timeout;

  /// Current configured external signer URL (null when unconfigured/disabled).
  String? get endpoint => _endpoint;

  /// Whether a user-configured external signer endpoint is active.
  bool get isAvailable => _endpoint != null && _endpoint!.isNotEmpty;

  /// Updates or clears the user-configured external signer endpoint at runtime.
  void configure({String? endpoint, String? token}) {
    _endpoint = _normalizeEndpoint(endpoint);
    _token = (token ?? '').trim().isEmpty ? null : token!.trim();
    debugPrint('[SignerJsModule] External signer configured=$isAvailable');
  }

  static String? _normalizeEndpoint(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return null;
    return trimmed;
  }

  @override
  String get moduleId => 'external_signer';

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_availChannel, (_) async => isAvailable);
    context.registerChannel(_signChannel, (dynamic args) async {
      dynamic payload = args;
      if (payload is List && payload.isNotEmpty) {
        payload = payload.first;
      }
      if (payload is String) {
        try {
          payload = jsonDecode(payload);
        } catch (_) {}
      }
      final req = payload is Map
          ? Map<String, dynamic>.from(payload)
          : <String, dynamic>{};
      return signRequest(req);
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }

  globalThis.pyroSigner = {
    isAvailable: function() {
      return sendMessage('$_availChannel', '{}').then(function(res) {
        return res === true || res === 'true';
      });
    },
    sign: function(req) {
      return sendMessage('$_signChannel', JSON.stringify(req || {})).then(function(res) {
        if (typeof res === 'string') {
          try { return JSON.parse(res); } catch (_) { return { ok: false, error: res }; }
        }
        return res || { ok: false, error: 'Empty signer response' };
      });
    }
  };
})();
''');
  }

  /// Forwards a neutral `SignRequest` JSON payload to the user-configured
  /// external signer endpoint. Returns `{ ok: false, code: ... }` when disabled
  /// or when the remote service rejects/fails.
  Future<Map<String, dynamic>> signRequest(Map<String, dynamic> req) async {
    if (!isAvailable) {
      return <String, dynamic>{
        'ok': false,
        'code': 'SIGNER_UNCONFIGURED',
        'error': 'No external signer endpoint configured',
      };
    }

    final url = (req['url'] ?? '').toString().trim();
    if (url.isEmpty) {
      return <String, dynamic>{
        'ok': false,
        'code': 'INVALID_REQUEST',
        'error': 'Missing required "url" field',
      };
    }

    final outbound = <String, dynamic>{
      'url': url,
      'method': (req['method'] ?? 'GET').toString().toUpperCase(),
      'headers': req['headers'] is Map ? req['headers'] : <String, dynamic>{},
      if (req['body'] != null) 'body': req['body'],
      'ts_ms': req['ts_ms'] ?? DateTime.now().millisecondsSinceEpoch,
    };

    final reqHeaders = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };

    final uri = Uri.parse(_endpoint!);
    final encodedBody = jsonEncode(outbound);

    try {
      Map<String, dynamic> resp;
      if (_httpHandler != null) {
        resp = await _httpHandler(uri, reqHeaders, encodedBody);
      } else {
        final httpResp = await http
            .post(uri, headers: reqHeaders, body: encodedBody)
            .timeout(timeout);
        resp = <String, dynamic>{
          'status': httpResp.statusCode,
          'headers': httpResp.headers,
          'body': httpResp.body,
        };
      }

      final status = (resp['status'] as num?)?.toInt() ?? 0;
      final rawBody = (resp['body'] ?? '').toString();
      Map<String, dynamic> parsed = <String, dynamic>{};
      if (rawBody.isNotEmpty) {
        final decoded = jsonDecode(rawBody);
        if (decoded is Map) {
          parsed = Map<String, dynamic>.from(decoded);
        }
      }

      if (status >= 200 && status < 300 && parsed['ok'] == true) {
        return <String, dynamic>{
          'ok': true,
          'headers': parsed['headers'] is Map
              ? Map<String, dynamic>.from(parsed['headers'] as Map)
              : <String, dynamic>{},
          if (parsed['device_id'] != null) 'device_id': parsed['device_id'],
          if (parsed['elapsed_ms'] != null) 'elapsed_ms': parsed['elapsed_ms'],
        };
      }

      final retryAfterHeader = resp['headers'] is Map
          ? ((resp['headers'] as Map)['retry-after'] ??
              (resp['headers'] as Map)['Retry-After'])
          : null;
      final retryAfter = parsed['retry_after_seconds'] ??
          int.tryParse((retryAfterHeader ?? '').toString());

      return <String, dynamic>{
        'ok': false,
        'status': status,
        'code': (parsed['code'] ?? (status == 401 ? 'UNAUTHORIZED' : status == 429 ? 'RATE_LIMITED' : status == 503 ? 'BUSY' : 'SIGNER_ERROR')).toString(),
        'error': (parsed['error'] ?? 'External signer returned HTTP $status').toString(),
        if (retryAfter != null) 'retry_after_seconds': retryAfter,
      };
    } catch (e) {
      debugPrint('[SignerJsModule] External signer request failed: $e');
      return <String, dynamic>{
        'ok': false,
        'code': 'SIGNER_UNAVAILABLE',
        'error': e.toString(),
      };
    }
  }
}
