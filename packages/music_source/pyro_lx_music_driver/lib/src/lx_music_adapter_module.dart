import 'dart:convert';

import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

/// LX Music (洛雪音乐) ecosystem adapter module for [JsRuntimeCore].
///
/// Injects `globalThis.lx` with `EVENT_NAMES`, `version`, `env`,
/// `currentScriptInfo`, `request`, `on`, `send`, `utils.crypto.md5`,
/// and `utils.buffer.from/toString`.
class LxMusicAdapterModule extends JsBridgeModule {
  LxMusicAdapterModule({
    this.version = '2.0.0',
    this.env = 'mobile',
    Map<String, dynamic>? currentScriptInfo,
  }) : currentScriptInfo = currentScriptInfo ?? const <String, dynamic>{};

  final String version;
  final String env;
  final Map<String, dynamic> currentScriptInfo;

  @override
  String get moduleId => 'lx_music_adapter';

  @override
  void install(JsModuleContext context) {
    final scriptInfoJson = jsonEncode(currentScriptInfo);
    final versionJson = jsonEncode(version);
    final envJson = jsonEncode(env);

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  var _handlers = {};

  function _toUtf8Bytes(str) {
    var bytes = [];
    for (var i = 0; i < str.length; i++) {
      var code = str.charCodeAt(i);
      if (code < 0x80) {
        bytes.push(code);
      } else if (code < 0x800) {
        bytes.push(0xc0 | (code >> 6), 0x80 | (code & 0x3f));
      } else {
        bytes.push(
          0xe0 | (code >> 12),
          0x80 | ((code >> 6) & 0x3f),
          0x80 | (code & 0x3f)
        );
      }
    }
    return bytes;
  }

  function _fromUtf8Bytes(bytes) {
    var out = '';
    var i = 0;
    while (i < bytes.length) {
      var c = bytes[i++];
      if (c < 0x80) {
        out += String.fromCharCode(c);
      } else if (c >= 0xc0 && c < 0xe0) {
        out += String.fromCharCode(((c & 0x1f) << 6) | (bytes[i++] & 0x3f));
      } else {
        out += String.fromCharCode(
          ((c & 0x0f) << 12) |
            ((bytes[i++] & 0x3f) << 6) |
            (bytes[i++] & 0x3f)
        );
      }
    }
    return out;
  }

  globalThis.lx = {
    EVENT_NAMES: {
      inited: 'inited',
      request: 'request',
      updateAlert: 'updateAlert'
    },
    version: $versionJson,
    env: $envJson,
    currentScriptInfo: $scriptInfoJson,
    request: function(url, options, callback) {
      if (typeof options === 'function') {
        callback = options;
        options = {};
      }
      options = options || {};
      var req = {
        url: url,
        method: options.method || 'GET',
        headers: options.headers || {},
        body: options.body,
        form: options.form,
        formData: options.formData,
        timeout: options.timeout
      };
      if (globalThis.pyroNet && typeof globalThis.pyroNet.request === 'function') {
        globalThis.pyroNet.request(req).then(function(res) {
          var body = res && res.body !== undefined ? res.body : res;
          if (typeof callback === 'function') {
            callback(null, res, body);
          }
        }).catch(function(err) {
          if (typeof callback === 'function') {
            callback(err, null, null);
          }
        });
      } else if (typeof callback === 'function') {
        callback(new Error('pyroNet.request is not available'), null, null);
      }
      return function() {};
    },
    on: function(event, handler) {
      if (typeof handler !== 'function') { return; }
      if (!_handlers[event]) {
        _handlers[event] = [];
      }
      _handlers[event].push(handler);
    },
    send: function(event, data) {
      var list = _handlers[event] || [];
      var results = [];
      for (var i = 0; i < list.length; i++) {
        results.push(list[i](data));
      }
      if (results.length === 1) {
        return Promise.resolve(results[0]);
      }
      return Promise.all(results);
    },
    utils: {
      crypto: {
        md5: function(str) {
          if (globalThis.pyroCrypto && typeof globalThis.pyroCrypto.md5 === 'function') {
            return globalThis.pyroCrypto.md5(String(str ?? ''));
          }
          throw new Error('pyroCrypto.md5 is not available');
        }
      },
      buffer: {
        from: function(data, encoding) {
          if (Array.isArray(data)) {
            return data.slice();
          }
          var str = String(data ?? '');
          if (encoding === 'hex') {
            var hexBytes = [];
            for (var i = 0; i < str.length; i += 2) {
              hexBytes.push(parseInt(str.substr(i, 2), 16));
            }
            return hexBytes;
          }
          return _toUtf8Bytes(str);
        },
        toString: function(buf, encoding) {
          var bytes = Array.isArray(buf) ? buf : [];
          if (encoding === 'hex') {
            return bytes.map(function(b) {
              return ('0' + (b & 0xff).toString(16)).slice(-2);
            }).join('');
          }
          if (encoding === 'base64' && globalThis.pyroCrypto && typeof globalThis.pyroCrypto.base64Encode === 'function') {
            return globalThis.pyroCrypto.base64Encode(_fromUtf8Bytes(bytes));
          }
          return _fromUtf8Bytes(bytes);
        }
      }
    }
  };
})();
''');
  }

  /// Triggers handlers registered via `lx.on('request', ...)` with [params].
  Future<Map<String, dynamic>> invokeLxRequest(
    JsRuntimeCore runtime,
    Map<String, dynamic> params,
  ) async {
    final encodedParams = jsonEncode(params);
    final result = await runtime.evaluateAsync('''
(async function() {
  if (!globalThis.lx || typeof globalThis.lx.send !== 'function') {
    throw new Error('globalThis.lx is not initialized');
  }
  var res = await globalThis.lx.send('request', $encodedParams);
  return JSON.stringify(res ?? {});
})()
''');

    if (result.isError) {
      throw StateError('LX request failed: ${result.stringResult}');
    }

    final raw = result.stringResult;
    if (raw.isEmpty || raw == 'null' || raw == 'undefined') {
      return <String, dynamic>{};
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{'data': decoded};
  }
}
