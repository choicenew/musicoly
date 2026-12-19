import 'dart:async';

import 'package:flutter/foundation.dart';

import '../js_bridge_module.dart';

/// Log callback for [ConsoleJsModule].
typedef ConsoleLogCallback = void Function(String level, String message);

/// Routes JS `console.log`, `console.warn`, and `console.error` to [debugPrint]
/// or an optional [onLog] callback.
class ConsoleJsModule extends JsBridgeModule {
  ConsoleJsModule({this.onLog});

  static const String _channelName = '__pyro_console__';

  /// Optional custom log sink. Defaults to [debugPrint].
  final ConsoleLogCallback? onLog;

  @override
  String get moduleId => 'console';

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_channelName, (dynamic args) {
      String level = 'log';
      String message = '';
      if (args is Map) {
        level = args['level']?.toString() ?? 'log';
        message = args['message']?.toString() ?? '';
      } else if (args != null) {
        message = args.toString();
      }

      if (onLog != null) {
        onLog!(level, message);
      } else {
        debugPrint('[JS:$level] $message');
      }
      return null;
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  function formatArgs(args) {
    return Array.prototype.slice.call(args).map(function(a) {
      if (typeof a === 'object' && a !== null) {
        try { return JSON.stringify(a); } catch (e) { return String(a); }
      }
      return String(a);
    }).join(' ');
  }
  function send(level, args) {
    sendMessage('$_channelName', JSON.stringify({ level: level, message: formatArgs(args) }));
  }
  globalThis.console = globalThis.console || {};
  globalThis.console.log = function() { send('log', arguments); };
  globalThis.console.warn = function() { send('warn', arguments); };
  globalThis.console.error = function() { send('error', arguments); };
})();
''');
  }
}
