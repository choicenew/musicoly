import 'package:flutter/material.dart';

/// Represents a Hetu (`.ht`) music source plugin in the Plugin Manager UI.
class PluginEntry {
  final String id;
  final String name;
  final String? version;
  final String? author;
  final String? description;
  final String? sourceUrl;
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
      capabilities: capabilities ?? this.capabilities,
      enabled: enabled ?? this.enabled,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// MusicFree / LX-style Plugin Manager UI for managing `.ht` (Hetu) plugins.
class PluginManagerPage extends StatefulWidget {
  final List<PluginEntry>? initialPlugins;
  final Future<PluginEntry?> Function()? onImportFromFile;
  final Future<PluginEntry?> Function(String url)? onImportFromUrl;
  final Future<void> Function(String pluginId, bool enabled)? onTogglePlugin;
  final Future<void> Function(String pluginId)? onRemovePlugin;
  final Future<void> Function(String pluginId)? onUpdatePlugin;

  const PluginManagerPage({
    super.key,
    this.initialPlugins,
    this.onImportFromFile,
    this.onImportFromUrl,
    this.onTogglePlugin,
    this.onRemovePlugin,
    this.onUpdatePlugin,
  });

  @override
  State<PluginManagerPage> createState() => _PluginManagerPageState();
}

class _PluginManagerPageState extends State<PluginManagerPage> {
  late List<PluginEntry> _plugins;
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();
    _plugins = List<PluginEntry>.from(widget.initialPlugins ?? const []);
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
        if (mounted) {
          _showSnackBar('导入失败: $e', isError: true);
        }
      } finally {
        if (mounted) {
          setState(() => _isImporting = false);
        }
      }
      return;
    }

    // Fallback dialog when no file-picker callback is wired.
    final pathController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('从本地文件导入 .ht 插件'),
        content: TextField(
          controller: pathController,
          decoration: const InputDecoration(
            labelText: '.ht 文件路径',
            hintText: '/path/to/plugin.ht',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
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
      final fileName = path.split('/').last.replaceAll('.ht', '');
      final entry = PluginEntry(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        name: fileName.isEmpty ? '未命名插件' : fileName,
        version: '1.0.0',
        description: '本地导入: $path',
        capabilities: const ['搜索', '播放'],
      );
      _upsertPlugin(entry);
      debugPrint('[PluginManagerPage] Imported local plugin: $path');
      if (mounted) {
        _showSnackBar('已导入插件: ${entry.name}');
      }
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
          title: const Text('从 URL 导入 .ht 插件'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  labelText: '插件脚本 URL',
                  hintText: 'https://example.com/plugin.ht',
                  border: const OutlineInputBorder(),
                  errorText: errorText,
                ),
                keyboardType: TextInputType.url,
                autofocus: true,
              ),
              const SizedBox(height: 8),
              Text(
                '支持导入兼容荷图 (Hetu) 引擎的 .ht 音源脚本',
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
        final rawName = uri.pathSegments.isNotEmpty
            ? uri.pathSegments.last.replaceAll('.ht', '')
            : uri.host;
        imported = PluginEntry(
          id: 'url_${DateTime.now().millisecondsSinceEpoch}',
          name: rawName.isEmpty ? uri.host : rawName,
          version: '1.0.0',
          sourceUrl: result,
          description: '在线导入: $result',
          capabilities: const ['搜索', '播放'],
        );
      }

      if (imported != null && mounted) {
        _upsertPlugin(imported);
        debugPrint('[PluginManagerPage] Imported plugin from URL: $result');
        _showSnackBar('已导入插件: ${imported.name}');
      }
    } catch (e) {
      debugPrint('[PluginManagerPage] Import from URL failed: $e');
      if (mounted) {
        _showSnackBar('在线导入失败: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  void _upsertPlugin(PluginEntry entry) {
    setState(() {
      final index = _plugins.indexWhere((p) => p.id == entry.id);
      if (index >= 0) {
        _plugins[index] = entry;
      } else {
        _plugins.add(entry);
      }
    });
  }

  Future<void> _togglePlugin(PluginEntry plugin, bool enabled) async {
    final index = _plugins.indexWhere((p) => p.id == plugin.id);
    if (index < 0) return;

    setState(() {
      _plugins[index] = plugin.copyWith(enabled: enabled);
    });

    try {
      await widget.onTogglePlugin?.call(plugin.id, enabled);
      debugPrint(
        '[PluginManagerPage] Plugin ${plugin.id} enabled=$enabled',
      );
    } catch (e) {
      debugPrint('[PluginManagerPage] Toggle plugin failed: $e');
      if (mounted) {
        setState(() {
          _plugins[index] = plugin.copyWith(enabled: !enabled);
        });
        _showSnackBar('切换状态失败: $e', isError: true);
      }
    }
  }

  Future<void> _removePlugin(PluginEntry plugin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除插件'),
        content: Text('确定要移除插件「${plugin.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await widget.onRemovePlugin?.call(plugin.id);
      if (mounted) {
        setState(() {
          _plugins.removeWhere((p) => p.id == plugin.id);
        });
        debugPrint('[PluginManagerPage] Removed plugin ${plugin.id}');
        _showSnackBar('已移除插件: ${plugin.name}');
      }
    } catch (e) {
      debugPrint('[PluginManagerPage] Remove plugin failed: $e');
      if (mounted) {
        _showSnackBar('删除失败: $e', isError: true);
      }
    }
  }

  Future<void> _updatePlugin(PluginEntry plugin) async {
    try {
      await widget.onUpdatePlugin?.call(plugin.id);
      debugPrint('[PluginManagerPage] Updated plugin ${plugin.id}');
      if (mounted) {
        _showSnackBar('已检查更新: ${plugin.name}');
      }
    } catch (e) {
      debugPrint('[PluginManagerPage] Update plugin failed: $e');
      if (mounted) {
        _showSnackBar('更新失败: $e', isError: true);
      }
    }
  }

  void _showPluginDetails(PluginEntry plugin) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plugin.name,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                if (plugin.version != null)
                  Chip(
                    label: Text(
                      plugin.version!.startsWith('v')
                          ? plugin.version!
                          : 'v${plugin.version}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (plugin.author != null && plugin.author!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '作者: ${plugin.author}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
            if (plugin.description != null &&
                plugin.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(plugin.description!),
            ],
            if (plugin.capabilities.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: plugin.capabilities
                    .map(
                      (cap) => Chip(
                        label: Text(cap),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (plugin.sourceUrl != null && plugin.sourceUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '来源: ${plugin.sourceUrl}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
            if (plugin.errorMessage != null &&
                plugin.errorMessage!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  plugin.errorMessage!,
                  style: TextStyle(
                    color: Theme.of(ctx).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('动态插件中心 (Plugin Manager)'),
        actions: [
          IconButton(
            tooltip: '从 URL 导入',
            onPressed: _isImporting ? null : _handleImportFromUrl,
            icon: const Icon(Icons.link),
          ),
          IconButton(
            tooltip: '导入 .ht 插件文件',
            onPressed: _isImporting ? null : _handleImportFromFile,
            icon: const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isImporting) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _plugins.isEmpty ? _buildEmptyState() : _buildPluginList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.extension_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              '暂无已安装的 .ht 插件',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '支持从本地 .ht 文件或在线 URL 导入荷图 (Hetu) 音乐源插件',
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
                  label: const Text('导入 .ht 插件文件'),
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

  Widget _buildPluginList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: _plugins.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final plugin = _plugins[index];
        final hasError =
            plugin.errorMessage != null && plugin.errorMessage!.isNotEmpty;
        final metaParts = <String>[
          if (plugin.version != null && plugin.version!.isNotEmpty)
            plugin.version!.startsWith('v')
                ? plugin.version!
                : 'v${plugin.version}',
          if (plugin.author != null && plugin.author!.isNotEmpty)
            plugin.author!,
        ];
        final subtitleText = hasError
            ? plugin.errorMessage!
            : (plugin.description?.isNotEmpty == true
                ? plugin.description!
                : plugin.capabilities.join(' · '));

        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            onTap: () => _showPluginDetails(plugin),
            leading: CircleAvatar(
              backgroundColor: hasError
                  ? Theme.of(context).colorScheme.errorContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              child: hasError
                  ? Icon(
                      Icons.warning_amber_rounded,
                      color: Theme.of(context).colorScheme.error,
                    )
                  : Text('${index + 1}'),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    plugin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    metaParts.join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
            subtitle: subtitleText.isNotEmpty
                ? Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hasError
                        ? TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          )
                        : null,
                  )
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: plugin.enabled,
                  onChanged: (value) => _togglePlugin(plugin, value),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    switch (action) {
                      case 'details':
                        _showPluginDetails(plugin);
                        break;
                      case 'update':
                        _updatePlugin(plugin);
                        break;
                      case 'remove':
                        _removePlugin(plugin);
                        break;
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'details', child: Text('插件详情')),
                    PopupMenuItem(value: 'update', child: Text('检查更新')),
                    PopupMenuItem(value: 'remove', child: Text('移除插件')),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
