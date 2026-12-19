import 'dart:async';

/// Handler signature for JS-to-Dart bridge channels.
typedef JsChannelHandler = FutureOr<dynamic> Function(dynamic args);

/// Context passed to a [JsBridgeModule] during installation.
abstract interface class JsModuleContext {
  /// Registers a Dart handler for a named JS bridge channel.
  void registerChannel(String channel, JsChannelHandler handler);

  /// Injects and evaluates a JavaScript snippet in the runtime.
  void injectScript(String js);
}

/// Base contract for pluggable JavaScript runtime modules.
abstract class JsBridgeModule {
  /// Unique identifier for this module.
  String get moduleId;

  /// Installs channels and JS shims into the provided [context].
  FutureOr<void> install(JsModuleContext context);

  /// Releases resources held by this module.
  FutureOr<void> dispose() {}
}
