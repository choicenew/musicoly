import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

/// A [PluginSourceDriver] that executes JavaScript plugins (Spotube JS plugins,
/// LX Music `.js` sources, MusicFree `.js` plugins) in an isolated Node.js
/// sandbox with built-in Spotube & LX compatibility shims.
class JsPluginDriver implements PluginSourceDriver {
  final String _id;
  final String _name;
  final String _version;
  final String _nodeExecutable;

  Process? _process;
  StreamSubscription<String>? _stdoutSub;
  final Map<int, Completer<dynamic>> _pending = {};
  int _nextId = 1;

  JsPluginDriver({
    required String id,
    required String name,
    required String version,
    String nodeExecutable = 'node',
  })  : _id = id,
        _name = name,
        _version = version,
        _nodeExecutable = nodeExecutable;

  @override
  String get pluginId => _id;

  @override
  String get pluginName => _name;

  @override
  String get pluginVersion => _version;

  static const String _bootstrapScript = r'''
const readline = require('readline');
const vm = require('vm');
const https = require('https');
const http = require('http');
const crypto = require('crypto');

const lxHandlers = {};
const sandbox = {
  console: { log: () => {}, warn: () => {}, error: () => {} },
  fetch: async (url, options = {}) => {
    const res = await globalThis.fetch(url, options);
    const text = await res.text();
    return { status: res.status, text: async () => text, json: async () => JSON.parse(text) };
  },
  crypto,
  Buffer,
  setTimeout,
  clearTimeout,
  lx: {
    EVENT_NAMES: { request: 'request', inited: 'inited', updateAlert: 'updateAlert' },
    on: (event, handler) => { lxHandlers[event] = handler; },
    send: async () => {},
    request: (url, options, cb) => {
      const lib = url.startsWith('https') ? https : http;
      const req = lib.request(url, { method: (options && options.method) || 'GET', headers: (options && options.headers) || {} }, (res) => {
        let body = '';
        res.on('data', (c) => body += c);
        res.on('end', () => {
          let parsed = body;
          try { parsed = JSON.parse(body); } catch (_) {}
          cb(null, { statusCode: res.statusCode, body: parsed, headers: res.headers });
        });
      });
      req.on('error', (err) => cb(err, null));
      if (options && options.body) req.write(typeof options.body === 'string' ? options.body : JSON.stringify(options.body));
      req.end();
    },
  },
  module: { exports: {} },
  exports: {},
};
sandbox.global = sandbox;
sandbox.globalThis = sandbox;
const context = vm.createContext(sandbox);

const rl = readline.createInterface({ input: process.stdin, terminal: false });
rl.on('line', async (line) => {
  if (!line.trim()) return;
  let id = null;
  try {
    const req = JSON.parse(line);
    id = req.id;
    const { method, params = {} } = req;
    let result = null;
    if (method === 'loadScript') {
      vm.runInContext(params.script || '', context);
      result = { ok: true };
    } else if (method === 'invokeMethod') {
      const fn = context[params.name] || (context.module && context.module.exports && context.module.exports[params.name]);
      if (typeof fn === 'function') {
        result = await fn(...(params.args || []));
      } else if (params.name === 'lxRequest' && typeof lxHandlers.request === 'function') {
        result = await lxHandlers.request(...(params.args || []));
      } else {
        throw new Error('Method not found: ' + params.name);
      }
    } else if (method === 'unload') {
      result = { ok: true };
    }
    process.stdout.write(JSON.stringify({ id, result }) + '\n');
  } catch (err) {
    process.stdout.write(JSON.stringify({ id, error: String(err && err.message ? err.message : err) }) + '\n');
  }
});
''';

  Future<void> _ensureProcess() async {
    if (_process != null) return;
    _process = await Process.start(_nodeExecutable, ['-e', _bootstrapScript]);
    _stdoutSub = _process!.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
      if (line.trim().isEmpty) return;
      try {
        final msg = jsonDecode(line) as Map<String, dynamic>;
        final id = msg['id'] as int?;
        if (id != null) {
          final completer = _pending.remove(id);
          if (completer != null) {
            if (msg['error'] != null) {
              completer.completeError(Exception(msg['error'].toString()));
            } else {
              completer.complete(msg['result']);
            }
          }
        }
      } catch (e) {
        debugPrint('JsPluginDriver parse error: $e');
      }
    });
  }

  Future<dynamic> _call(String method, [Map<String, dynamic>? params]) async {
    await _ensureProcess();
    final id = _nextId++;
    final completer = Completer<dynamic>();
    _pending[id] = completer;
    _process!.stdin.writeln(jsonEncode({
      'id': id,
      'method': method,
      'params': params ?? const <String, dynamic>{},
    }));
    await _process!.stdin.flush();
    return completer.future;
  }

  @override
  Future<void> loadScript(String scriptContent) async {
    await _call('loadScript', {'script': scriptContent});
  }

  @override
  Future<dynamic> invokeMethod(String methodName, [List<dynamic>? args]) async {
    return await _call('invokeMethod', {
      'name': methodName,
      'args': args ?? const [],
    });
  }

  @override
  Future<void> unload() async {
    if (_process != null) {
      try {
        await _call('unload');
      } catch (_) {}
      await _stdoutSub?.cancel();
      _stdoutSub = null;
      _process!.kill();
      _process = null;
    }
    for (final c in _pending.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('JsPluginDriver unloaded'));
      }
    }
    _pending.clear();
  }
}
