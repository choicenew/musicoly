import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'js_plugin_engine_service.dart';

/// Represents a catalog item fetched from a local or remote third-party plugin store JSON feed.
class StorePluginItem {
  final String id;
  final String name;
  final String version;
  final String? author;
  final String category;
  final String runtime;
  final String url;
  final String? description;
  final List<String> capabilities;
  final String storeSource;

  const StorePluginItem({
    required this.id,
    required this.name,
    this.version = '1.0.0',
    this.author,
    this.category = '音源',
    this.runtime = 'pyroJs',
    required this.url,
    this.description,
    this.capabilities = const [],
    required this.storeSource,
  });
}

/// Manages remote third-party plugin store subscriptions (Musicoly `plugins_index.json`,
/// MusicFree JSON subscription feeds, and direct `.js` URLs) plus persistent installed
/// plugin records backed by [SharedPreferences] and [JsPluginEngineService].
class PluginStoreService {
  PluginStoreService({
    required this.engine,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  static const String _kStoreUrlsKey = 'musicoly_plugin_store_urls_v1';
  static const String _kInstalledScriptsKey = 'musicoly_installed_js_plugins_v1';

  /// Default open-source index hosted right in this repository.
  static const String defaultOfficialIndexUrl =
      'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/plugins_index.json';

  final JsPluginEngineService engine;
  final http.Client _http;

  /// Loads subscribed third-party store URLs (always seeded with [defaultOfficialIndexUrl] on first run).
  Future<List<String>> getStoreUrls() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_kStoreUrlsKey);
    if (saved == null) {
      return <String>[defaultOfficialIndexUrl];
    }
    return saved;
  }

  /// Adds a third-party plugin store/subscription JSON URL.
  Future<List<String>> addStoreUrl(String url) async {
    final trimmed = url.trim();
    final uri = Uri.tryParse(trimmed);
    if (trimmed.isEmpty || uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw ArgumentError('请输入有效的 http/https 插件源地址');
    }
    final current = await getStoreUrls();
    if (!current.contains(trimmed)) {
      current.add(trimmed);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kStoreUrlsKey, current);
      debugPrint('[PluginStoreService] Added store source: $trimmed');
    }
    return current;
  }

  /// Removes a subscribed store URL.
  Future<List<String>> removeStoreUrl(String url) async {
    final current = await getStoreUrls();
    current.remove(url);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kStoreUrlsKey, current);
    debugPrint('[PluginStoreService] Removed store source: $url');
    return current;
  }

  /// Fetches and merges plugin catalogs from all subscribed store URLs.
  /// Supports both Musicoly `plugins_index.json` and MusicFree subscription JSON format.
  Future<List<StorePluginItem>> fetchCatalog({List<String>? storeUrls}) async {
    final urls = storeUrls ?? await getStoreUrls();
    final merged = <String, StorePluginItem>{};

    for (final storeUrl in urls) {
      try {
        final resp = await _http
            .get(Uri.parse(storeUrl))
            .timeout(const Duration(seconds: 15));
        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          debugPrint('[PluginStoreService] Store HTTP ${resp.statusCode}: $storeUrl');
          continue;
        }
        final items = parseStoreIndexJson(resp.body, sourceUrl: storeUrl);
        for (final item in items) {
          merged.putIfAbsent(item.url, () => item);
        }
      } catch (e) {
        debugPrint('[PluginStoreService] Failed fetching store $storeUrl: $e');
      }
    }
    return merged.values.toList(growable: false);
  }

  /// Parses Musicoly `plugins_index.json` or MusicFree `{ "plugins": [{ "name", "url", "version" }] }`.
  static List<StorePluginItem> parseStoreIndexJson(
    String rawJson, {
    required String sourceUrl,
  }) {
    final decoded = jsonDecode(rawJson);
    List<dynamic> entries = const [];
    if (decoded is Map && decoded['plugins'] is List) {
      entries = decoded['plugins'] as List<dynamic>;
    } else if (decoded is List) {
      entries = decoded;
    }

    final results = <StorePluginItem>[];
    for (final raw in entries) {
      if (raw is! Map) continue;
      final url = (raw['url'] ?? '').toString().trim();
      if (url.isEmpty) continue;
      final name = (raw['name'] ?? url.split('/').last).toString().trim();
      final id = (raw['id'] ?? 'store_${url.hashCode.abs()}').toString();
      final runtime = (raw['runtime'] ?? _inferRuntime(name, url)).toString();
      final category = (raw['category'] ?? '音源').toString();
      final caps = raw['capabilities'] is List
          ? (raw['capabilities'] as List).map((e) => e.toString()).toList()
          : const <String>[];
      results.add(StorePluginItem(
        id: id,
        name: name,
        version: (raw['version'] ?? '1.0.0').toString(),
        author: raw['author']?.toString(),
        category: category,
        runtime: runtime,
        url: url,
        description: raw['description']?.toString(),
        capabilities: caps,
        storeSource: sourceUrl,
      ));
    }
    return results;
  }

  static String _inferRuntime(String name, String url) {
    final hint = '$name $url'.toLowerCase();
    if (hint.contains('spotube')) return 'spotube';
    if (hint.contains('lx')) return 'lxMusic';
    if (hint.contains('musicfree') || hint.contains('music_free')) return 'musicFree';
    return 'pyroJs';
  }

  /// Downloads a plugin script from [item.url], executes it in QuickJS, and persists it.
  Future<LoadedJsPlugin> installFromStore(StorePluginItem item) async {
    final loaded = await engine.loadFromUrl(item.url);
    await _persistInstalledRecord(
      id: loaded.id,
      name: loaded.name,
      url: item.url,
      enabled: loaded.enabled,
    );
    return loaded;
  }

  /// Persists a locally or remotely imported plugin URL so it can be restored later.
  Future<void> _persistInstalledRecord({
    required String id,
    required String name,
    required String url,
    required bool enabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kInstalledScriptsKey);
    final list = raw == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    list.removeWhere((e) => e['url'] == url || e['id'] == id);
    list.add({'id': id, 'name': name, 'url': url, 'enabled': enabled});
    await prefs.setString(_kInstalledScriptsKey, jsonEncode(list));
  }

  /// Removes a persisted installed plugin record and unloads its QuickJS runtime.
  Future<void> uninstallPlugin(String pluginId) async {
    await engine.unloadPlugin(pluginId);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kInstalledScriptsKey);
    if (raw == null) return;
    final list = (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((e) => e['id'] != pluginId)
        .toList();
    await prefs.setString(_kInstalledScriptsKey, jsonEncode(list));
  }
}
