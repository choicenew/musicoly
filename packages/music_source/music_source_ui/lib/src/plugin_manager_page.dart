import 'package:flutter/material.dart';

/// Supported plugin runtime ecosystems.
enum PluginRuntimeType {
  pyroJs('JS', 'Pyro JS 标准'),
  lxMusic('LX', 'LX Music (.js)'),
  musicFree('MF', 'MusicFree (.js)'),
  spotube('SP', 'Spotube JS'),
  legacyHetu('HT', '河图兼容 (.ht)');

  final String badge;
  final String label;
  const PluginRuntimeType(this.badge, this.label);
}

/// Represents a music source / lyrics / metadata plugin in the Plugin Center.
class PluginEntry {
  final String id;
  final String name;
  final String? version;
  final String? author;
  final String? description;
  final String? sourceUrl;
  final String category;
  final PluginRuntimeType runtime;
  final List<String> capabilities;
  final bool enabled;
  final String? errorMessage;

  const PluginEntry({
    required this.id,
    required this.name,
    this.version,
    this.author,
    this.description,
    this.sourceUrl,
    this.category = '音源',
    this.runtime = PluginRuntimeType.pyroJs,
    this.capabilities = const [],
    this.enabled = true,
    this.errorMessage,
  });

  PluginEntry copyWith({
    String? id,
    String? name,
    String? version,
    String? author,
    String? description,
    String? sourceUrl,
    String? category,
    PluginRuntimeType? runtime,
    List<String>? capabilities,
    bool? enabled,
    String? errorMessage,
  }) {
    return PluginEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      version: version ?? this.version,
      author: author ?? this.author,
      description: description ?? this.description,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      category: category ?? this.category,
      runtime: runtime ?? this.runtime,
      capabilities: capabilities ?? this.capabilities,
      enabled: enabled ?? this.enabled,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Curated open-source JS plugin store catalog (safe & legal defaults).
const List<PluginEntry> _kDefaultStoreCatalog = [
  PluginEntry(
    id: 'store_telegram_channel_js',
    name: 'Telegram 私有频道云曲库 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community (inspired by TeleMusic)',
    category: '音源',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/telegram_channel_plugin.js',
    description: '通过 Telegram Bot API 读取私有频道/群组中的音频文件，把你的 Telegram 变成免服务器个人云音乐库。',
    capabilities: ['search', 'getStreamUrl', 'cloud', 'telegram'],
  ),
  PluginEntry(
    id: 'store_spotube_radio_js',
    name: 'Spotube · 全球开放电台 (Real JS)',
    version: '1.0.0',
    author: 'Musicoly / Spotube JS',
    category: '音源',
    runtime: PluginRuntimeType.spotube,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/spotube_radio_plugin.js',
    description: '真实遵循 Spotube JS (globalThis.SpotubePlugin) 规范的开放电台插件，免 Key 搜索并直连播放全球电台流。',
    capabilities: ['search', 'getStreamUrl', 'radio', 'Spotube JS'],
  ),
  PluginEntry(
    id: 'store_radio_browser_js',
    name: 'Radio Browser 全球开放电台 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '电台播客',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/radio_browser_plugin.js',
    description: '免 Key 接入全球开放电台目录（radio-browser.info），搜索并直接播放真实电台音频流。',
    capabilities: ['search', 'getStreamUrl', 'radio'],
  ),
  PluginEntry(
    id: 'store_podcast_itunes_rss_js',
    name: 'Podcasts 播客订阅 (iTunes & RSS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '电台播客',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/podcast_itunes_rss_plugin.js',
    description: '免 Key 搜索全球播客（iTunes Podcast API），解析 RSS 订阅源并直接播放最新单集音频。',
    capabilities: ['search', 'getEpisodes', 'getStreamUrl', 'podcast'],
  ),
  PluginEntry(
    id: 'store_lrclib_lyrics',
    name: 'LRCLIB 同步歌词 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '歌词',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/lrclib_lyrics_plugin.js',
    description: '开源免 Key 同步歌词刮削插件，自动匹配 LRC 同步歌词与纯文本歌词。',
    capabilities: ['getLyrics', 'scrapeLyrics'],
  ),
  PluginEntry(
    id: 'store_musicbrainz_scraper',
    name: 'MusicBrainz / CoverArt 刮削 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '刮削',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/musicbrainz_scraper_plugin.js',
    description: '开源免 Key 音乐元信息与专辑封面刮削插件（MusicBrainz + Cover Art Archive）。',
    capabilities: ['scrapeMetadata', 'getArtwork'],
  ),
  PluginEntry(
    id: 'store_lastfm_scrobbler',
    name: 'Last.fm Scrobbler (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '上报',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/lastfm_scrobbler_plugin.js',
    description: '插件化 Last.fm 听歌上报脚本，支持 onNowPlaying / onScrobble / onLove。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove'],
  ),
  PluginEntry(
    id: 'store_listenbrainz_scrobbler',
    name: 'ListenBrainz Scrobbler (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '上报',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/listenbrainz_scrobbler_plugin.js',
    description: '开源 ListenBrainz 听歌记录上报插件，使用 User Token 提交播放历史与反馈。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove'],
  ),
  PluginEntry(
    id: 'store_discord_rpc',
    name: 'Discord Rich Presence (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '上报',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/discord_rpc_plugin.js',
    description: '将当前播放曲目、专辑封面与 Listening 状态同步到 Discord 个人资料。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove', 'onPause', 'onStop'],
  ),
  PluginEntry(
    id: 'store_music_lib_adapter',
    name: 'music-lib 多源适配器 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '音源',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/music_lib_adapter_plugin.js',
    description: '对齐 guohuiyuan/music-lib 结构的多源搜索、音质回退与歌词适配器。',
    capabilities: ['search', 'getStreamUrl', 'getLyrics', 'parseLink'],
  ),
  PluginEntry(
    id: 'store_sodam_source_adapter',
    name: 'sodam 音源适配器 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '音源',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/sodam_source_adapter_plugin.js',
    description: '对齐 sodahub-org/sodam 规范的音源适配器（支持实际音质标示与纯音乐识别）。',
    capabilities: ['search', 'getStreamUrl', 'getLyrics'],
  ),
  PluginEntry(
    id: 'store_external_signer_template',
    name: '外部签名桥接音源模板 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: '音源',
    runtime: PluginRuntimeType.pyroJs,
    sourceUrl: 'https://raw.githubusercontent.com/choicenew/musicoly/main/docs/plugins/external_signer_source_plugin.js',
    description: '通用 JS 插件模板：通过 globalThis.pyroSigner 调用外部签名服务，不侵入主 App。',
    capabilities: ['search', 'getStreamUrl', 'signerBridge'],
  ),
];

/// Modern JS Plugin Center & Store supporting Pyro JS, LX Music, MusicFree,
/// Spotube JS, and legacy Hetu (`.ht`) compatibility.
class PluginManagerPage extends StatefulWidget {
  final List<PluginEntry>? initialPlugins;
  final Future<PluginEntry?> Function()? onImportFromFile;
  final Future<PluginEntry?> Function(String url)? onImportFromUrl;
  final Future<void> Function(String pluginId, bool enabled)? onTogglePlugin;
  final Future<void> Function(String pluginId)? onRemovePlugin;
  final Future<void> Function(String pluginId)? onUpdatePlugin;
  final Future<List<String>> Function()? onLoadStoreSources;
  final Future<List<String>> Function(String url)? onAddStoreSource;
  final Future<List<String>> Function(String url)? onRemoveStoreSource;
  final Future<List<PluginEntry>> Function()? onFetchRemoteCatalog;
  final Future<PluginEntry?> Function(PluginEntry entry)? onInstallFromStore;

  const PluginManagerPage({
    super.key,
    this.initialPlugins,
    this.onImportFromFile,
    this.onImportFromUrl,
    this.onTogglePlugin,
    this.onRemovePlugin,
    this.onUpdatePlugin,
    this.onLoadStoreSources,
    this.onAddStoreSource,
    this.onRemoveStoreSource,
    this.onFetchRemoteCatalog,
    this.onInstallFromStore,
  });

  @override
  State<PluginManagerPage> createState() => _PluginManagerPageState();
}

class _PluginManagerPageState extends State<PluginManagerPage> {
  late List<PluginEntry> _plugins;
  List<PluginEntry> _remoteCatalog = const [];
  List<String> _storeSources = const [];
  bool _isImporting = false;
  bool _isRefreshingStore = false;
  String _searchQuery = '';
  String _selectedCategory = '全部';

  static const List<String> _categories = [
    '全部',
    '音源',
    '歌词',
    '上报',
    '刮削',
    '电台播客',
    '元信息',
  ];

  @override
  void initState() {
    super.initState();
    _plugins = List<PluginEntry>.from(widget.initialPlugins ?? const []);
    _refreshStore();
  }

  List<PluginEntry> get _combinedCatalog {
    final map = <String, PluginEntry>{};
    for (final item in _remoteCatalog) {
      map[item.id] = item;
    }
    for (final item in _kDefaultStoreCatalog) {
      map.putIfAbsent(item.id, () => item);
    }
    return map.values.toList(growable: false);
  }

  Future<void> _refreshStore() async {
    if (widget.onFetchRemoteCatalog == null && widget.onLoadStoreSources == null) {
      return;
    }
    setState(() => _isRefreshingStore = true);
    try {
      final sources = widget.onLoadStoreSources != null
          ? await widget.onLoadStoreSources!()
          : _storeSources;
      final catalog = widget.onFetchRemoteCatalog != null
          ? await widget.onFetchRemoteCatalog!()
          : _remoteCatalog;
      if (mounted) {
        setState(() {
          _storeSources = sources;
          _remoteCatalog = catalog;
        });
      }
      debugPrint('[PluginManagerPage] Refreshed store: ${catalog.length} remote items from ${sources.length} sources');
    } catch (e) {
      debugPrint('[PluginManagerPage] Store refresh failed: $e');
    } finally {
      if (mounted) setState(() => _isRefreshingStore = false);
    }
  }

  Future<void> _showStoreSourcesDialog() async {
    final urlController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('第三方插件商店订阅源'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '支持订阅 Musicoly plugins_index.json 或 MusicFree 插件仓库 JSON，添加后自动聚合进「插件商店」。',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: urlController,
                        decoration: const InputDecoration(
                          labelText: '插件源 JSON URL',
                          hintText: 'https://example.com/plugins_index.json',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        final url = urlController.text.trim();
                        if (url.isEmpty || widget.onAddStoreSource == null) return;
                        try {
                          final updated = await widget.onAddStoreSource!(url);
                          urlController.clear();
                          setDialogState(() => _storeSources = updated);
                          await _refreshStore();
                          if (mounted) _showSnackBar('已添加订阅源并刷新商店');
                        } catch (e) {
                          if (mounted) _showSnackBar('添加失败: $e', isError: true);
                        }
                      },
                      child: const Text('添加'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_storeSources.isEmpty)
                  Text(
                    '当前仅显示内置索引（连接外部源后可实时拉取第三方插件）',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _storeSources.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final src = _storeSources[i];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.rss_feed_rounded, size: 18),
                          title: Text(
                            src,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed: () async {
                              if (widget.onRemoveStoreSource == null) return;
                              final updated = await widget.onRemoveStoreSource!(src);
                              setDialogState(() => _storeSources = updated);
                              await _refreshStore();
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await _refreshStore();
                setDialogState(() {});
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('刷新'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('完成'),
            ),
          ],
        ),
      ),
    );
    urlController.dispose();
  }

  PluginRuntimeType _detectRuntime(String source) {
    final lower = source.toLowerCase();
    if (lower.endsWith('.ht')) return PluginRuntimeType.legacyHetu;
    if (lower.contains('lx')) return PluginRuntimeType.lxMusic;
    if (lower.contains('musicfree') || lower.contains('music_free')) {
      return PluginRuntimeType.musicFree;
    }
    if (lower.contains('spotube')) return PluginRuntimeType.spotube;
    return PluginRuntimeType.pyroJs;
  }

  void _upsertPlugin(PluginEntry entry) {
    setState(() {
      final idx = _plugins.indexWhere((p) => p.id == entry.id);
      if (idx >= 0) {
        _plugins[idx] = entry;
      } else {
        _plugins.insert(0, entry);
      }
    });
  }

  Future<void> _handleImportFromFile() async {
    if (_isImporting) return;
    if (widget.onImportFromFile != null) {
      setState(() => _isImporting = true);
      try {
        final imported = await widget.onImportFromFile!();
        if (imported != null && mounted) {
          _upsertPlugin(imported);
          _showSnackBar('已导入插件: ${imported.name}');
        }
      } catch (e) {
        debugPrint('[PluginManagerPage] Import from file failed: $e');
        if (mounted) _showSnackBar('导入失败: $e', isError: true);
      } finally {
        if (mounted) setState(() => _isImporting = false);
      }
      return;
    }

    final pathController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入本地 JS / 插件文件'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: pathController,
              decoration: const InputDecoration(
                labelText: '插件文件路径 (.js / manifest.json)',
                hintText: '/path/to/source.js',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            Text(
              '主推标准 QuickJS 插件（Pyro JS / LX Music / MusicFree / Spotube）。亦兼容旧版河图 .ht 脚本。',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('导入'),
          ),
        ],
      ),
    );

    final path = pathController.text.trim();
    pathController.dispose();
    if (confirmed == true && path.isNotEmpty) {
      final runtime = _detectRuntime(path);
      final raw = path.split(RegExp(r'[/\\]')).last;
      final cleanName = raw
          .replaceAll(RegExp(r'\.(js|json|ht)$', caseSensitive: false), '');
      final entry = PluginEntry(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName.isEmpty ? '未命名插件' : cleanName,
        version: '1.0.0',
        runtime: runtime,
        description: '本地导入: $path',
        capabilities: runtime == PluginRuntimeType.legacyHetu
            ? const ['Legacy 兼容']
            : const ['QuickJS 沙盒', '搜索', '解析'],
      );
      _upsertPlugin(entry);
      debugPrint('[PluginManagerPage] Imported local plugin: $path (${runtime.name})');
      if (mounted) _showSnackBar('已导入插件: ${entry.name}');
    }
  }

  Future<void> _handleImportFromUrl() async {
    if (_isImporting) return;
    final urlController = TextEditingController();
    String? errorText;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('从 URL 导入 JS 插件'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  labelText: '插件脚本或 manifest.json URL',
                  hintText: 'https://example.com/plugin.js',
                  border: const OutlineInputBorder(),
                  errorText: errorText,
                ),
                keyboardType: TextInputType.url,
                autofocus: true,
              ),
              const SizedBox(height: 8),
              Text(
                '支持 Pyro JS、LX Music、MusicFree、Spotube JS（兼容旧版河图 .ht）。',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final url = urlController.text.trim();
                final uri = Uri.tryParse(url);
                if (url.isEmpty || uri == null || !uri.hasScheme) {
                  setDialogState(() {
                    errorText = '请输入有效的 http/https URL';
                  });
                  return;
                }
                Navigator.of(ctx).pop(url);
              },
              child: const Text('导入'),
            ),
          ],
        ),
      ),
    );
    urlController.dispose();

    if (result == null || result.isEmpty) return;

    setState(() => _isImporting = true);
    try {
      PluginEntry? imported;
      if (widget.onImportFromUrl != null) {
        imported = await widget.onImportFromUrl!(result);
      } else {
        final uri = Uri.parse(result);
        final runtime = _detectRuntime(result);
        final rawName = uri.pathSegments.isNotEmpty
            ? uri.pathSegments.last
                .replaceAll(RegExp(r'\.(js|json|ht)$', caseSensitive: false), '')
            : uri.host;
        imported = PluginEntry(
          id: 'url_${DateTime.now().millisecondsSinceEpoch}',
          name: rawName.isEmpty ? uri.host : rawName,
          version: '1.0.0',
          sourceUrl: result,
          runtime: runtime,
          description: '在线导入: $result',
          capabilities: runtime == PluginRuntimeType.legacyHetu
              ? const ['Legacy 兼容']
              : const ['QuickJS 沙盒', '搜索', '解析'],
        );
      }

      if (imported != null && mounted) {
        _upsertPlugin(imported);
        debugPrint('[PluginManagerPage] Imported plugin from URL: $result');
        _showSnackBar('已导入插件: ${imported.name}');
      }
    } catch (e) {
      debugPrint('[PluginManagerPage] Import from URL failed: $e');
      if (mounted) _showSnackBar('在线导入失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _handleTogglePlugin(PluginEntry plugin, bool enabled) async {
    try {
      if (widget.onTogglePlugin != null) {
        await widget.onTogglePlugin!(plugin.id, enabled);
      }
      setState(() {
        final idx = _plugins.indexWhere((p) => p.id == plugin.id);
        if (idx >= 0) _plugins[idx] = _plugins[idx].copyWith(enabled: enabled);
      });
    } catch (e) {
      debugPrint('[PluginManagerPage] Toggle failed: $e');
      if (mounted) _showSnackBar('操作失败: $e', isError: true);
    }
  }

  Future<void> _handleRemovePlugin(PluginEntry plugin) async {
    try {
      if (widget.onRemovePlugin != null) {
        await widget.onRemovePlugin!(plugin.id);
      }
      setState(() => _plugins.removeWhere((p) => p.id == plugin.id));
      if (mounted) _showSnackBar('已移除插件: ${plugin.name}');
    } catch (e) {
      debugPrint('[PluginManagerPage] Remove failed: $e');
      if (mounted) _showSnackBar('移除失败: $e', isError: true);
    }
  }

  Future<void> _installFromStore(PluginEntry item) async {
    if (_isImporting) return;
    if (widget.onInstallFromStore != null &&
        item.sourceUrl != null &&
        item.sourceUrl!.isNotEmpty) {
      setState(() => _isImporting = true);
      try {
        final loaded = await widget.onInstallFromStore!(item);
        if (loaded != null && mounted) {
          _upsertPlugin(loaded.copyWith(enabled: true));
          debugPrint('[PluginManagerPage] Installed remote plugin: ${loaded.id}');
          _showSnackBar('已下载并加载插件: ${loaded.name}');
        }
      } catch (e) {
        debugPrint('[PluginManagerPage] Store install failed: $e');
        if (mounted) _showSnackBar('安装失败: $e', isError: true);
      } finally {
        if (mounted) setState(() => _isImporting = false);
      }
      return;
    }
    _upsertPlugin(item.copyWith(enabled: true));
    debugPrint('[PluginManagerPage] Installed from catalog: ${item.id}');
    _showSnackBar('已添加插件: ${item.name}');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final catalog = _combinedCatalog;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('JS 插件中心'),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.storefront_outlined, size: 18),
                text: '插件商店 (${catalog.length})',
              ),
              Tab(
                icon: const Icon(Icons.extension_outlined, size: 18),
                text: '已安装 (${_plugins.length})',
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: '第三方插件商店订阅源',
              onPressed: _showStoreSourcesDialog,
              icon: const Icon(Icons.rss_feed_rounded),
            ),
            IconButton(
              tooltip: '从 URL 导入 .js / manifest.json',
              onPressed: _isImporting ? null : _handleImportFromUrl,
              icon: const Icon(Icons.link),
            ),
            IconButton(
              tooltip: '导入本地 .js / manifest.json 插件',
              onPressed: _isImporting ? null : _handleImportFromFile,
              icon: const Icon(Icons.file_upload_outlined),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_isImporting || _isRefreshingStore)
              const LinearProgressIndicator(minHeight: 2),
            // Engine status banner
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, color: cs.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'QuickJS 插件引擎就绪 · 支持订阅第三方插件仓库 JSON、LX Music、MusicFree、Spotube JS（兼容旧版 .ht）',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildStoreTab(context),
                  _buildInstalledTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreTab(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _combinedCatalog.where((p) {
      final matchesCat =
          _selectedCategory == '全部' || p.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (p.description?.toLowerCase().contains(q) ?? false) ||
          p.runtime.label.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            decoration: InputDecoration(
              hintText: '搜索 JS 插件（音源 / 歌词 / 上报 / 刮削 / 电台 / 播客）',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = _categories[idx];
              final selected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final item = filtered[idx];
              final installed = _plugins.any((p) => p.id == item.id);
              return _buildPluginCard(
                context,
                item,
                trailing: installed
                    ? OutlinedButton.icon(
                        onPressed: () => _handleRemovePlugin(item),
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('已安装'),
                      )
                    : FilledButton.icon(
                        onPressed: () => _installFromStore(item),
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: const Text('安装'),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInstalledTab(BuildContext context) {
    if (_plugins.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.javascript_rounded,
                size: 72,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 12),
              Text(
                '暂未安装任何插件',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '前往「插件商店」一键添加，或导入本地 / 在线 .js 插件',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _isImporting ? null : _handleImportFromFile,
                    icon: const Icon(Icons.file_upload_outlined),
                    label: const Text('导入 .js / manifest.json'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isImporting ? null : _handleImportFromUrl,
                    icon: const Icon(Icons.link),
                    label: const Text('从 URL 导入'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _plugins.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final plugin = _plugins[index];
        return _buildPluginCard(
          context,
          plugin,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: plugin.enabled,
                onChanged: (v) => _handleTogglePlugin(plugin, v),
              ),
              IconButton(
                tooltip: '移除插件',
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: () => _handleRemovePlugin(plugin),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPluginCard(
    BuildContext context,
    PluginEntry plugin, {
    required Widget trailing,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final badgeColor = switch (plugin.runtime) {
      PluginRuntimeType.pyroJs => cs.primary,
      PluginRuntimeType.lxMusic => const Color(0xFF10B981),
      PluginRuntimeType.musicFree => const Color(0xFF8B5CF6),
      PluginRuntimeType.spotube => const Color(0xFF0EA5E9),
      PluginRuntimeType.legacyHetu => Colors.orange,
    };

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                plugin.runtime.badge,
                style: TextStyle(
                  color: badgeColor,
                  fontWeight: FontWeight.w800,
                  fontSize: plugin.runtime == PluginRuntimeType.legacyHetu ? 9 : 11,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          plugin.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (plugin.version != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          'v${plugin.version}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (plugin.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      plugin.description!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (plugin.capabilities.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: plugin.capabilities.map((cap) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            cap,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
