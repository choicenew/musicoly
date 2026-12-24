import 'package:flutter/foundation.dart';
import 'package:pyro_music/features/plugin/plugin_source_contract.dart';
import 'ad_section_plugin.dart';
import 'default_local_plugin.dart';

/// Sandbox & Host Runtime Manager for Dynamic External Plugins
class PluginRuntimeContainer {
  static final PluginRuntimeContainer _instance =
      PluginRuntimeContainer._internal();
  factory PluginRuntimeContainer() => _instance;

  final Map<String, PluginSourceContract> _plugins = {};
  bool _adStreamEnabled = true;

  PluginRuntimeContainer._internal() {
    // Register built-in default local plugin & toggleable native ad stream plugin
    registerPlugin(DefaultLocalPlugin());
    if (_adStreamEnabled) {
      registerPlugin(AdSectionPlugin(enabled: true));
    }
  }

  /// Whether the native in-stream sponsor ad plugin is currently enabled.
  bool get isAdStreamEnabled =>
      _adStreamEnabled && _plugins.containsKey(AdSectionPlugin.id);

  /// Cleanly toggle the native ad stream plugin without coupling UI to ad code.
  void setAdStreamEnabled(bool enabled) {
    _adStreamEnabled = enabled;
    if (enabled) {
      registerPlugin(AdSectionPlugin(enabled: true));
    } else {
      unregisterPlugin(AdSectionPlugin.id);
    }
    debugPrint('[PluginRuntimeContainer] Ad stream enabled: $enabled');
  }

  /// Register an external or built-in dynamic plugin
  void registerPlugin(PluginSourceContract plugin) {
    _plugins[plugin.pluginId] = plugin;
    if (plugin.pluginId == AdSectionPlugin.id) {
      _adStreamEnabled = true;
    }
  }

  /// Unregister a plugin by ID
  void unregisterPlugin(String pluginId) {
    _plugins.remove(pluginId);
    if (pluginId == AdSectionPlugin.id) {
      _adStreamEnabled = false;
    }
  }

  /// Get plugin instance by ID
  PluginSourceContract? getPlugin(String pluginId) {
    return _plugins[pluginId];
  }

  /// Get list of all currently active plugins
  List<PluginSourceContract> getActivePlugins() {
    return _plugins.values.toList();
  }

  /// Get all active plugin IDs
  List<String> getActivePluginIds() {
    return _plugins.keys.toList();
  }
}
