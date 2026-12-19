import 'dart:async';

import '../js_bridge_module.dart';

/// Provides lightweight in-memory KV storage `pyroStorage.get/set/remove` to JS.
class StorageJsModule extends JsBridgeModule {
  StorageJsModule({Map<String, dynamic>? initialData})
      : _store = initialData != null
            ? Map<String, dynamic>.from(initialData)
            : <String, dynamic>{};

  static const String _getChannel = '__pyro_storage_get__';
  static const String _setChannel = '__pyro_storage_set__';
  static const String _removeChannel = '__pyro_storage_remove__';

  final Map<String, dynamic> _store;

  @override
  String get moduleId => 'storage';

  /// Reads a value by [key] from the in-memory store.
  dynamic get(String key) => _store[key];

  /// Writes [value] for [key] into the in-memory store.
  void set(String key, dynamic value) {
    _store[key] = value;
  }

  /// Removes [key] from the in-memory store.
  void remove(String key) {
    _store.remove(key);
  }

  /// Clears all entries in the in-memory store.
  void clear() {
    _store.clear();
  }

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_getChannel, (dynamic args) {
      final key = _extractKey(args);
      if (key == null) return null;
      return _store[key];
    });

    context.registerChannel(_setChannel, (dynamic args) {
      if (args is Map && args['key'] != null) {
        _store[args['key'].toString()] = args['value'];
      }
      return null;
    });

    context.registerChannel(_removeChannel, (dynamic args) {
      final key = _extractKey(args);
      if (key != null) {
        _store.remove(key);
      }
      return null;
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  globalThis.pyroStorage = {
    get: function(key) {
      return sendMessage('$_getChannel', JSON.stringify({ key: String(key) }));
    },
    set: function(key, value) {
      return sendMessage('$_setChannel', JSON.stringify({ key: String(key), value: value }));
    },
    remove: function(key) {
      return sendMessage('$_removeChannel', JSON.stringify({ key: String(key) }));
    }
  };
})();
''');
  }

  @override
  FutureOr<void> dispose() {
    _store.clear();
  }

  String? _extractKey(dynamic args) {
    if (args is Map && args['key'] != null) {
      return args['key'].toString();
    }
    return args?.toString();
  }
}
