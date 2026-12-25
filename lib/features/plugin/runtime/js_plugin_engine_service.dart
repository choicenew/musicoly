import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

import 'signer_js_module.dart';

/// Supported JS plugin runtimes hosted on top of `flutter_js` (`pyro_js_plugin_core`).
enum JsPluginEcosystem {
  pyroJs,
  spotube,
  lxMusic,
  musicFree,
}

/// Metadata returned after successfully loading a JS plugin into QuickJS.
class LoadedJsPlugin {
  final String id;
  final String name;
  final String version;
  final String? author;
  final String? description;
  final String? sourceUrl;
  final JsPluginEcosystem ecosystem;
  final List<String> capabilities;
  final bool enabled;

  const LoadedJsPlugin({
    required this.id,
    required this.name,
    this.version = '1.0.0',
    this.author,
    this.description,
    this.sourceUrl,
    this.ecosystem = JsPluginEcosystem.pyroJs,
    this.capabilities = const ['QuickJS'],
    this.enabled = true,
  });

  LoadedJsPlugin copyWith({bool? enabled}) {
    return LoadedJsPlugin(
      id: id,
      name: name,
      version: version,
      author: author,
      description: description,
      sourceUrl: sourceUrl,
      ecosystem: ecosystem,
      capabilities: capabilities,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Injects Spotube (`globalThis.SpotubePlugin`), LX Music (`globalThis.lx`),
/// and MusicFree (`require('axios')` / `require('crypto-js')`) shims into
/// [JsRuntimeCore] so community JS plugins execute directly via `flutter_js`.
class _UnifiedMusicEcosystemModule extends JsBridgeModule {
  @override
  String get moduleId => 'unified_music_ecosystems';

  @override
  void install(JsModuleContext context) {
    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }

  // CommonJS base
  globalThis.module = globalThis.module || { exports: {} };
  globalThis.exports = globalThis.module.exports;

  // Spotube JS adapter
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

  // LX Music (洛雪) JS adapter
  var _lxHandlers = {};
  globalThis.lx = globalThis.lx || {
    EVENT_NAMES: { inited: 'inited', request: 'request', updateAlert: 'updateAlert' },
    version: '2.0.0',
    env: 'mobile',
    currentScriptInfo: {},
    request: function(url, options, callback) {
      if (typeof options === 'function') { callback = options; options = {}; }
      options = options || {};
      var req = { url: url, method: options.method || 'GET', headers: options.headers || {}, body: options.body };
      if (globalThis.pyroNet && typeof globalThis.pyroNet.request === 'function') {
        globalThis.pyroNet.request(req).then(function(res) {
          var body = res && res.body !== undefined ? res.body : res;
          if (typeof callback === 'function') { callback(null, res, body); }
        }).catch(function(err) {
          if (typeof callback === 'function') { callback(err, null, null); }
        });
      } else if (typeof callback === 'function') {
        callback(new Error('pyroNet.request unavailable'), null, null);
      }
      return function() {};
    },
    on: function(event, handler) {
      if (typeof handler !== 'function') { return; }
      _lxHandlers[event] = _lxHandlers[event] || [];
      _lxHandlers[event].push(handler);
    },
    send: function(event, data) {
      var list = _lxHandlers[event] || [];
      return list.length > 0 ? list[0](data) : null;
    },
    utils: {
      crypto: {
        md5: function(str) {
          if (globalThis.pyroCrypto && typeof globalThis.pyroCrypto.md5 === 'function') {
            return globalThis.pyroCrypto.md5(String(str || ''));
          }
          return '';
        }
      },
      buffer: {
        from: function(str, enc) {
          return {
            _raw: String(str || ''),
            toString: function(outEnc) {
              if (outEnc === 'base64' && globalThis.pyroCrypto) {
                return globalThis.pyroCrypto.base64Encode(this._raw);
              }
              return this._raw;
            }
          };
        }
      }
    }
  };
  globalThis.__pyroLxHandlers = _lxHandlers;

  // MusicFree CommonJS require shim
  function _axiosRequest(config) {
    if (!globalThis.pyroNet || typeof globalThis.pyroNet.request !== 'function') {
      return Promise.reject(new Error('pyroNet.request unavailable'));
    }
    return globalThis.pyroNet.request(config || {}).then(function(res) {
      var body = res && res.body !== undefined ? res.body : res;
      if (typeof body === 'string') {
        try { body = JSON.parse(body); } catch (_) {}
      }
      return { data: body, status: (res && (res.statusCode || res.status)) || 200, headers: (res && res.headers) || {} };
    });
  }
  var _axiosShim = function(cfg) { return _axiosRequest(cfg); };
  _axiosShim.request = _axiosRequest;
  _axiosShim.get = function(url, cfg) { return _axiosRequest(Object.assign({}, cfg || {}, { url: url, method: 'GET' })); };
  _axiosShim.post = function(url, data, cfg) { return _axiosRequest(Object.assign({}, cfg || {}, { url: url, method: 'POST', body: data })); };
  _axiosShim.default = _axiosShim;

  var _cryptoJsShim = {
    MD5: function(input) {
      if (globalThis.pyroCrypto && typeof globalThis.pyroCrypto.md5 === 'function') {
        return globalThis.pyroCrypto.md5(String(input || ''));
      }
      return '';
    }
  };

  if (typeof globalThis.require !== 'function') {
    globalThis.require = function(name) {
      if (name === 'axios') { return _axiosShim; }
      if (name === 'crypto-js') { return _cryptoJsShim; }
      throw new Error('Unsupported require module: ' + name);
    };
  }
})();
''');
  }
}

/// Manages real QuickJS (`flutter_js`) sandboxes for Musicoly's JS plugin ecosystem:
/// Spotube JS, LX Music (洛雪) `.js`, MusicFree `.js`, Pyro JS, Scrobbler & Scraper plugins.
class JsPluginEngineService {
  JsPluginEngineService({
    JsRuntimeFactory? runtimeFactory,
    String? signerEndpoint,
    String? signerToken,
    SignerHttpHandler? signerHttpHandler,
  })  : _runtimeFactory = runtimeFactory,
        _signerEndpoint = signerEndpoint,
        _signerToken = signerToken,
        _signerHttpHandler = signerHttpHandler;

  final JsRuntimeFactory? _runtimeFactory;
  String? _signerEndpoint;
  String? _signerToken;
  final SignerHttpHandler? _signerHttpHandler;
  final Map<String, JsRuntimeCore> _runtimes = {};
  final Map<String, SignerJsModule> _signers = {};
  final Map<String, LoadedJsPlugin> _plugins = {};

  /// Updates the optional user-provided external signer endpoint for loaded
  /// and future QuickJS plugin sandboxes (never bundled in main app).
  void configureExternalSigner({String? endpoint, String? token}) {
    _signerEndpoint = endpoint;
    _signerToken = token;
    for (final s in _signers.values) {
      s.configure(endpoint: endpoint, token: token);
    }
  }

  /// All currently loaded JS plugins.
  List<LoadedJsPlugin> get plugins => _plugins.values.toList(growable: false);

  /// Detects the target JS ecosystem from script content or filename.
  static JsPluginEcosystem detectEcosystem(String script, {String? fileNameOrUrl}) {
    final hint = (fileNameOrUrl ?? '').toLowerCase();
    if (hint.contains('spotube') || script.contains('SpotubePlugin')) {
      return JsPluginEcosystem.spotube;
    }
    if (hint.contains('lx') || script.contains('globalThis.lx') || script.contains('lx.on(')) {
      return JsPluginEcosystem.lxMusic;
    }
    if (hint.contains('musicfree') ||
        hint.contains('music_free') ||
        script.contains("require('axios')") ||
        script.contains('require("axios")')) {
      return JsPluginEcosystem.musicFree;
    }
    return JsPluginEcosystem.pyroJs;
  }

  /// Loads and initializes a JS plugin script inside an isolated `flutter_js` runtime.
  Future<LoadedJsPlugin> loadScript({
    required String id,
    required String script,
    String? fallbackName,
    String? sourceUrl,
    JsPluginEcosystem? ecosystemOverride,
  }) async {
    await unloadPlugin(id);

    final ecosystem = ecosystemOverride ?? detectEcosystem(script, fileNameOrUrl: sourceUrl ?? fallbackName);
    final signerModule = SignerJsModule(
      endpoint: _signerEndpoint,
      token: _signerToken,
      httpHandler: _signerHttpHandler,
    );
    final core = JsRuntimeCore(runtimeFactory: _runtimeFactory);
    core.registerModule(ConsoleJsModule());
    core.registerModule(NetworkJsModule(requestHandler: _performHttpRequest));
    core.registerModule(CryptoJsModule());
    core.registerModule(StorageJsModule());
    core.registerModule(HtmlParserJsModule());
    core.registerModule(signerModule);
    core.registerModule(_UnifiedMusicEcosystemModule());
    await core.init();
    _signers[id] = signerModule;

    final evalRes = core.evaluate(script);
    if (evalRes.isError) {
      await core.dispose();
      throw StateError('Failed to evaluate JS plugin "$id": ${evalRes.stringResult}');
    }

    // Attempt to read plugin metadata (`manifest()` or `module.exports`).
    String name = fallbackName ?? id;
    String version = '1.0.0';
    String? author;
    String? description;
    final capabilities = <String>['QuickJS'];

    try {
      final metaRes = await core.evaluateAsync('''
(async function() {
  var m = null;
  if (typeof globalThis.manifest === 'function') {
    m = await globalThis.manifest();
  } else if (globalThis.SpotubePlugin && typeof globalThis.SpotubePlugin.manifest === 'function') {
    m = await globalThis.SpotubePlugin.manifest();
  } else if (globalThis.module && globalThis.module.exports) {
    var exp = globalThis.module.exports;
    if (typeof exp.manifest === 'function') {
      m = await exp.manifest();
    } else if (exp.platform || exp.name) {
      m = {
        name: exp.name || exp.platform,
        version: exp.version || '1.0.0',
        author: exp.author,
        description: exp.description
      };
    }
  }
  return JSON.stringify(m || null);
})()
''');
      if (!metaRes.isError && metaRes.stringResult.isNotEmpty && metaRes.stringResult != 'null') {
        final decoded = jsonDecode(metaRes.stringResult);
        if (decoded is Map) {
          name = (decoded['name'] ?? name).toString();
          version = (decoded['version'] ?? version).toString();
          author = decoded['author']?.toString();
          description = decoded['description']?.toString();
          if (decoded['capabilities'] is List) {
            for (final c in decoded['capabilities'] as List) {
              capabilities.add(c.toString());
            }
          }
        }
      }
    } catch (e) {
      debugPrint('[JsPluginEngineService] manifest() read skipped for $id: $e');
    }

    switch (ecosystem) {
      case JsPluginEcosystem.spotube:
        capabilities.add('Spotube JS');
      case JsPluginEcosystem.lxMusic:
        capabilities.add('LX Music');
      case JsPluginEcosystem.musicFree:
        capabilities.add('MusicFree');
      case JsPluginEcosystem.pyroJs:
        capabilities.add('Pyro JS');
    }

    final plugin = LoadedJsPlugin(
      id: id,
      name: name,
      version: version,
      author: author,
      description: description,
      sourceUrl: sourceUrl,
      ecosystem: ecosystem,
      capabilities: capabilities.toSet().toList(growable: false),
    );
    _runtimes[id] = core;
    _plugins[id] = plugin;
    debugPrint('[JsPluginEngineService] Loaded plugin $id ($name v$version, ${ecosystem.name})');
    return plugin;
  }

  /// Loads a JS plugin from a local file path.
  Future<LoadedJsPlugin> loadFromFile(String filePath) async {
    final file = File(filePath);
    final script = await file.readAsString();
    final rawName = file.uri.pathSegments.isNotEmpty ? file.uri.pathSegments.last : filePath;
    final cleanName = rawName.replaceAll(RegExp(r'\.(js|json)$', caseSensitive: false), '');
    final id = 'js_local_${cleanName}_${DateTime.now().millisecondsSinceEpoch}';
    return loadScript(id: id, script: script, fallbackName: cleanName, sourceUrl: filePath);
  }

  /// Downloads and loads a JS plugin from an HTTP/HTTPS URL.
  Future<LoadedJsPlugin> loadFromUrl(String url) async {
    final uri = Uri.parse(url);
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('HTTP ${response.statusCode} fetching $url');
    }
    final rawName = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : uri.host;
    final cleanName = rawName.replaceAll(RegExp(r'\.(js|json)$', caseSensitive: false), '');
    final id = 'js_url_${cleanName}_${DateTime.now().millisecondsSinceEpoch}';
    return loadScript(id: id, script: response.body, fallbackName: cleanName, sourceUrl: url);
  }

  /// Invokes `search(query, page)` on a loaded Spotube / MusicFree / Pyro JS plugin.
  Future<dynamic> search(String pluginId, String query, {int page = 1}) async {
    return _invoke(pluginId, 'search', <dynamic>[query, page]);
  }

  /// Invokes `getStreamUrl(track)` on a loaded JS plugin.
  Future<dynamic> getStreamUrl(String pluginId, dynamic track) async {
    return _invoke(pluginId, 'getStreamUrl', <dynamic>[track]);
  }

  /// Invokes `getLyrics(track)` on a loaded JS plugin.
  Future<dynamic> getLyrics(String pluginId, dynamic track) async {
    return _invoke(pluginId, 'getLyrics', <dynamic>[track]);
  }

  /// Invokes `scrapeMetadata(query)` on a loaded JS scraper plugin.
  Future<dynamic> scrapeMetadata(String pluginId, dynamic query) async {
    return _invoke(pluginId, 'scrapeMetadata', <dynamic>[query]);
  }

  /// Dispatches a Scrobbler hook (`onNowPlaying`, `onScrobble`, `onLove`) across enabled plugins.
  Future<void> dispatchScrobbleHook(String hookName, Map<String, dynamic> payload) async {
    for (final entry in _plugins.entries) {
      if (!entry.value.enabled) continue;
      final core = _runtimes[entry.key];
      if (core == null) continue;
      try {
        await core.evaluateAsync('''
(async function() {
  var arg = ${jsonEncode(payload)};
  if (typeof globalThis.$hookName === 'function') {
    return await globalThis.$hookName(arg);
  }
  if (globalThis.module && globalThis.module.exports && typeof globalThis.module.exports.$hookName === 'function') {
    return await globalThis.module.exports.$hookName(arg);
  }
  return null;
})()
''');
      } catch (e) {
        debugPrint('[JsPluginEngineService] Hook $hookName failed for ${entry.key}: $e');
      }
    }
  }

  void setEnabled(String pluginId, bool enabled) {
    final existing = _plugins[pluginId];
    if (existing != null) {
      _plugins[pluginId] = existing.copyWith(enabled: enabled);
      debugPrint('[JsPluginEngineService] Plugin $pluginId enabled=$enabled');
    }
  }

  Future<void> unloadPlugin(String pluginId) async {
    _plugins.remove(pluginId);
    _signers.remove(pluginId);
    final core = _runtimes.remove(pluginId);
    if (core != null) {
      await core.dispose();
    }
  }

  Future<dynamic> _invoke(String pluginId, String method, List<dynamic> args) async {
    final core = _runtimes[pluginId];
    if (core == null) {
      throw StateError('JS plugin "$pluginId" is not loaded');
    }
    final encodedMethod = jsonEncode(method);
    final encodedArgs = jsonEncode(args);
    final res = await core.evaluateAsync('''
(async function() {
  var fn = null;
  var ctx = null;
  if (globalThis.SpotubePlugin && typeof globalThis.SpotubePlugin[$encodedMethod] === 'function') {
    ctx = globalThis.SpotubePlugin; fn = ctx[$encodedMethod];
  } else if (globalThis.module && globalThis.module.exports && typeof globalThis.module.exports[$encodedMethod] === 'function') {
    ctx = globalThis.module.exports; fn = ctx[$encodedMethod];
  } else if (typeof globalThis[$encodedMethod] === 'function') {
    ctx = globalThis; fn = ctx[$encodedMethod];
  }
  if (!fn) {
    throw new Error('Method not found: ' + $encodedMethod);
  }
  var out = await fn.apply(ctx, $encodedArgs);
  return JSON.stringify(out === undefined ? null : out);
})()
''');
    if (res.isError) {
      throw StateError('JS plugin "$pluginId".$method failed: ${res.stringResult}');
    }
    final raw = res.stringResult;
    if (raw.isEmpty || raw == 'null' || raw == 'undefined') return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return raw;
    }
  }

  Future<Map<String, dynamic>> _performHttpRequest(Map<String, dynamic> req) async {
    final url = (req['url'] ?? '').toString();
    final method = (req['method'] ?? 'GET').toString().toUpperCase();
    final uri = Uri.parse(url);
    final httpReq = http.Request(method, uri);
    final headers = req['headers'];
    if (headers is Map) {
      headers.forEach((k, v) {
        if (k != null && v != null) {
          httpReq.headers[k.toString()] = v.toString();
        }
      });
    }
    final body = req['body'];
    if (body != null) {
      httpReq.body = body is String ? body : jsonEncode(body);
    }
    final streamed = await httpReq.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamed);
    return <String, dynamic>{
      'status': response.statusCode,
      'statusCode': response.statusCode,
      'headers': response.headers,
      'body': response.body,
    };
  }

  Future<void> dispose() async {
    final ids = _runtimes.keys.toList(growable: false);
    for (final id in ids) {
      await unloadPlugin(id);
    }
  }
}
