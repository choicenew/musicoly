import 'dart:convert';

import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

/// Spotube plugin ecosystem adapter module for [JsRuntimeCore].
///
/// Injects `globalThis.SpotubePlugin` and bridges `module.exports` for
/// unified dispatch of `search`, `getStreamUrl`, and `getLyrics`.
class SpotubeAdapterModule extends JsBridgeModule {
  @override
  String get moduleId => 'spotube_adapter';

  @override
  void install(JsModuleContext context) {
    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }

  globalThis.module = globalThis.module || { exports: {} };
  globalThis.exports = globalThis.module.exports;
  globalThis.SpotubePlugin = globalThis.SpotubePlugin || {};

  globalThis.__pyroSpotubeDispatch = async function(method, args) {
    var target = null;
    if (globalThis.SpotubePlugin && typeof globalThis.SpotubePlugin[method] === 'function') {
      target = globalThis.SpotubePlugin;
    } else if (globalThis.module && globalThis.module.exports && typeof globalThis.module.exports[method] === 'function') {
      target = globalThis.module.exports;
    }
    if (!target) {
      throw new Error('SpotubePlugin method not found: ' + method);
    }
    return await target[method].apply(target, args || []);
  };
})();
''');
  }

  /// Dispatches a Spotube plugin method (`search`, `getStreamUrl`, `getLyrics`, etc.).
  Future<dynamic> invokeMethod(
    JsRuntimeCore runtime,
    String method,
    List<dynamic> args,
  ) async {
    final encodedMethod = jsonEncode(method);
    final encodedArgs = jsonEncode(args);

    final result = await runtime.evaluateAsync('''
(async function() {
  if (typeof globalThis.__pyroSpotubeDispatch !== 'function') {
    throw new Error('SpotubeAdapterModule is not initialized');
  }
  var res = await globalThis.__pyroSpotubeDispatch($encodedMethod, $encodedArgs);
  return JSON.stringify(res === undefined ? null : res);
})()
''');

    if (result.isError) {
      throw StateError('Spotube method "$method" failed: ${result.stringResult}');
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

  /// Convenience wrapper for `search`.
  Future<dynamic> search(JsRuntimeCore runtime, String query, {int page = 1}) {
    return invokeMethod(runtime, 'search', <dynamic>[query, page]);
  }

  /// Convenience wrapper for `getStreamUrl`.
  Future<dynamic> getStreamUrl(JsRuntimeCore runtime, dynamic track) {
    return invokeMethod(runtime, 'getStreamUrl', <dynamic>[track]);
  }

  /// Convenience wrapper for `getLyrics`.
  Future<dynamic> getLyrics(JsRuntimeCore runtime, dynamic track) {
    return invokeMethod(runtime, 'getLyrics', <dynamic>[track]);
  }
}
