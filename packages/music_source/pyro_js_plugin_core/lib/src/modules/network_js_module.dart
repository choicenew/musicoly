import 'dart:async';
import 'dart:convert';

import '../js_bridge_module.dart';

/// Asynchronous HTTP request executor callback injected into [NetworkJsModule].
typedef JsNetworkRequestHandler = Future<Map<String, dynamic>> Function(
  Map<String, dynamic> req,
);

/// Provides `pyroNet.request(options)`, `pyroNet.get(url, options)`, and
/// `pyroNet.post(url, body, options)` to JS, decoupled from any HTTP client.
///
/// When a response contains a JSON `body` string, `data` is automatically
/// populated with the decoded JSON value while preserving the raw `body`.
/// For non-JSON bodies, `data` is set to `null`.
class NetworkJsModule extends JsBridgeModule {
  NetworkJsModule({required JsNetworkRequestHandler requestHandler})
      : _requestHandler = requestHandler;

  static const String _channelName = '__pyro_net_request__';

  final JsNetworkRequestHandler _requestHandler;

  @override
  String get moduleId => 'network';

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_channelName, (dynamic args) async {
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

      final rawResult = await _requestHandler(req);
      return _normalizeResponse(rawResult);
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  function normalizeResponse(res) {
    var obj = res;
    if (typeof obj === 'string') {
      try {
        obj = JSON.parse(obj);
      } catch (_) {
        obj = { body: obj, data: null };
      }
    }
    if (obj && typeof obj === 'object' && !Array.isArray(obj)) {
      if (!Object.prototype.hasOwnProperty.call(obj, 'data')) {
        if (typeof obj.body === 'string' && obj.body.trim().length > 0) {
          try {
            obj.data = JSON.parse(obj.body);
          } catch (_) {
            obj.data = null;
          }
        } else {
          obj.data = null;
        }
      }
    }
    return obj;
  }
  globalThis.pyroNet = {
    request: async function(options) {
      var res = await sendMessage('$_channelName', JSON.stringify(options || {}));
      return normalizeResponse(res);
    },
    get: async function(url, options) {
      var opts = Object.assign({}, options || {}, {
        url: url,
        method: 'GET'
      });
      return await globalThis.pyroNet.request(opts);
    },
    post: async function(url, body, options) {
      var opts = Object.assign({}, options || {}, {
        url: url,
        method: 'POST'
      });
      if (body !== undefined) {
        opts.body = body;
      }
      return await globalThis.pyroNet.request(opts);
    }
  };
})();
''');
  }

  Map<String, dynamic> _normalizeResponse(Map<String, dynamic> rawResult) {
    final result = Map<String, dynamic>.from(rawResult);
    if (!result.containsKey('data')) {
      final body = result['body'];
      if (body is String && body.trim().isNotEmpty) {
        try {
          result['data'] = jsonDecode(body);
        } catch (_) {
          result['data'] = null;
        }
      } else {
        result['data'] = null;
      }
    }
    return result;
  }
}
