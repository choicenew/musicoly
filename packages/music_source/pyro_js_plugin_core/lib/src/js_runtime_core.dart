import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_js/flutter_js.dart';

import 'js_bridge_module.dart';

/// Factory for creating a [JavascriptRuntime] instance.
typedef JsRuntimeFactory = JavascriptRuntime Function();

/// Modular JavaScript runtime core wrapping [JavascriptRuntime].
class JsRuntimeCore {
  JsRuntimeCore({JsRuntimeFactory? runtimeFactory})
      : _runtimeFactory = runtimeFactory ?? getJavascriptRuntime;

  final JsRuntimeFactory _runtimeFactory;
  final Map<String, JsBridgeModule> _modules = <String, JsBridgeModule>{};

  JavascriptRuntime? _runtime;
  bool _initialized = false;
  bool _disposed = false;

  /// Whether [init] has completed and the runtime is active.
  bool get isInitialized => _initialized && !_disposed;

  /// Unmodifiable view of registered module IDs.
  Iterable<String> get registeredModuleIds => _modules.keys;

  /// Registers a [JsBridgeModule]. Must be called before [init].
  void registerModule(JsBridgeModule module) {
    if (_disposed) {
      throw StateError('Cannot register module after JsRuntimeCore is disposed.');
    }
    if (_initialized) {
      throw StateError('Cannot register module after JsRuntimeCore is initialized.');
    }
    _modules[module.moduleId] = module;
  }

  /// Initializes the underlying [JavascriptRuntime] and installs all modules.
  Future<void> init() async {
    if (_disposed) {
      throw StateError('Cannot initialize a disposed JsRuntimeCore.');
    }
    if (_initialized) {
      return;
    }

    final runtime = _runtimeFactory();
    _runtime = runtime;
    final context = _RuntimeModuleContext(runtime);

    for (final module in _modules.values) {
      await module.install(context);
    }

    _initialized = true;
  }

  /// Evaluates synchronous JavaScript [code] and returns the raw [JsEvalResult].
  JsEvalResult evaluate(String code) {
    final runtime = _requireRuntime();
    return runtime.evaluate(code);
  }

  /// Evaluates JavaScript [code] (including Promises) and resolves the result.
  Future<JsEvalResult> evaluateAsync(String code) async {
    final runtime = _requireRuntime();
    final result = await runtime.evaluateAsync(code);
    runtime.executePendingJob();
    return runtime.handlePromise(result);
  }

  /// Disposes all registered modules and the underlying [JavascriptRuntime].
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _initialized = false;

    for (final module in _modules.values.toList().reversed) {
      try {
        await module.dispose();
      } catch (e) {
        debugPrint('JsRuntimeCore: error disposing module ${module.moduleId}: $e');
      }
    }
    _modules.clear();

    _runtime?.dispose();
    _runtime = null;
  }

  JavascriptRuntime _requireRuntime() {
    if (_disposed || !_initialized || _runtime == null) {
      throw StateError('JsRuntimeCore is not initialized.');
    }
    return _runtime!;
  }
}

class _RuntimeModuleContext implements JsModuleContext {
  _RuntimeModuleContext(this._runtime);

  final JavascriptRuntime _runtime;

  @override
  void registerChannel(String channel, JsChannelHandler handler) {
    _runtime.onMessage(channel, (dynamic args) async {
      try {
        final result = await handler(args);
        if (result == null) {
          return null;
        }
        if (result is String || result is num || result is bool) {
          return result;
        }
        return jsonEncode(result);
      } catch (e) {
        debugPrint('JsRuntimeCore channel "$channel" error: $e');
        rethrow;
      }
    });
  }

  @override
  void injectScript(String js) {
    final result = _runtime.evaluate(js);
    if (result.isError) {
      debugPrint('JsRuntimeCore injectScript error: ${result.stringResult}');
    }
  }
}
