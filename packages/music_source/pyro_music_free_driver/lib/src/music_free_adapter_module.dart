import 'dart:convert';

import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

/// MusicFree CommonJS plugin ecosystem adapter module for [JsRuntimeCore].
///
/// Injects lightweight CommonJS shims (`globalThis.module`, `globalThis.exports`,
/// and `globalThis.require` supporting `'axios'` and `'crypto-js'`).
class MusicFreeAdapterModule extends JsBridgeModule {
  @override
  String get moduleId => 'music_free_adapter';

  @override
  void install(JsModuleContext context) {
    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }

  globalThis.module = globalThis.module || { exports: {} };
  globalThis.exports = globalThis.module.exports;

  function _normalizeAxiosResponse(res) {
    var body = res && res.body !== undefined ? res.body : res;
    if (typeof body === 'string') {
      try {
        body = JSON.parse(body);
      } catch (_) {}
    }
    return {
      data: body,
      status: (res && (res.statusCode || res.status)) || 200,
      headers: (res && res.headers) || {}
    };
  }

  function _axiosRequest(config) {
    if (!globalThis.pyroNet || typeof globalThis.pyroNet.request !== 'function') {
      return Promise.reject(new Error('pyroNet.request is not available'));
    }
    return globalThis.pyroNet.request(config || {}).then(_normalizeAxiosResponse);
  }

  var _axiosShim = function(config) {
    return _axiosRequest(config);
  };
  _axiosShim.request = function(config) {
    return _axiosRequest(config);
  };
  _axiosShim.get = function(url, config) {
    var req = Object.assign({}, config || {}, { url: url, method: 'GET' });
    return _axiosRequest(req);
  };
  _axiosShim.post = function(url, data, config) {
    var req = Object.assign({}, config || {}, { url: url, method: 'POST', body: data });
    return _axiosRequest(req);
  };
  _axiosShim.default = _axiosShim;

  var _cryptoJsShim = {
    MD5: function(input) {
      if (globalThis.pyroCrypto && typeof globalThis.pyroCrypto.md5 === 'function') {
        return globalThis.pyroCrypto.md5(String(input ?? ''));
      }
      throw new Error('pyroCrypto.md5 is not available');
    },
    enc: {
      Utf8: {
        parse: function(s) { return String(s ?? ''); },
        stringify: function(s) { return String(s ?? ''); }
      },
      Base64: {
        parse: function(s) {
          return globalThis.pyroCrypto.base64Decode(String(s ?? ''));
        },
        stringify: function(s) {
          return globalThis.pyroCrypto.base64Encode(String(s ?? ''));
        }
      }
    }
  };

  globalThis.require = function(name) {
    if (name === 'axios') {
      return _axiosShim;
    }
    if (name === 'crypto-js') {
      return _cryptoJsShim;
    }
    throw new Error('Unsupported module in MusicFree shim: ' + name);
  };
})();
''');
  }

  /// Invokes `module.exports[method](...args)` and returns the decoded result.
  Future<dynamic> invokePluginMethod(
    JsRuntimeCore runtime,
    String method,
    List<dynamic> args,
  ) async {
    final encodedMethod = jsonEncode(method);
    final encodedArgs = jsonEncode(args);

    final result = await runtime.evaluateAsync('''
(async function() {
  var exp = globalThis.module && globalThis.module.exports;
  if (!exp || typeof exp[$encodedMethod] !== 'function') {
    throw new Error('MusicFree plugin method not found: ' + $encodedMethod);
  }
  var res = await exp[$encodedMethod].apply(exp, $encodedArgs);
  return JSON.stringify(res === undefined ? null : res);
})()
''');

    if (result.isError) {
      throw StateError('MusicFree method "$method" failed: ${result.stringResult}');
    }

    final raw = result.stringResult;
    if (raw.isEmpty || raw == 'null' || raw == 'undefined') {
      return null;
    }
    try {
      return jsonDecode(raw);
    } catch (_) {
      return raw;
    }
  }
}
