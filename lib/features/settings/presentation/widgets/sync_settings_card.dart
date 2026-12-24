import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/core/services/webdav_sync_service.dart';
import 'package:pyro_music/features/playlist/services/gist_gitee_sync_service.dart';
import 'package:pyro_music/features/playlist/services/playlist_service.dart';
import 'package:pyro_music/features/tv/tv_focus_wrapper.dart';

/// 跨设备同步与远程曲库设置卡片
///
/// 集成：
/// 1. GitHub Gist / Gitee 代码片段歌单同步（真实 REST API）
/// 2. WebDAV / Navidrome 远程曲库状态摘要与快捷跳转
/// 3. Android TV 遥控器 (D-pad) 模式开关（持久化至 SharedPreferences）
class SyncSettingsCard extends StatefulWidget {
  const SyncSettingsCard({super.key});

  @override
  State<SyncSettingsCard> createState() => _SyncSettingsCardState();
}

class _SyncSettingsCardState extends State<SyncSettingsCard> {
  final GistGiteeSyncService _syncService = GistGiteeSyncService();

  GistSyncProvider _provider = GistSyncProvider.github;
  GistSyncConfig? _config;
  bool _tvModeEnabled = false;
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    try {
      final provider = await _syncService.loadProvider();
      final config = await _syncService.loadConfig(provider: provider);
      final tvMode = await TvRemotePlatform.loadEnabled();
      if (!mounted) return;
      setState(() {
        _provider = provider;
        _config = config;
        _tvModeEnabled = tvMode;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('[SyncSettingsCard] 读取同步配置失败: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _switchProvider(GistSyncProvider provider) async {
    if (_provider == provider) return;
    setState(() => _provider = provider);
    try {
      await _syncService.saveProvider(provider);
      final config = await _syncService.loadConfig(provider: provider);
      if (!mounted) return;
      setState(() => _config = config);
    } catch (e) {
      debugPrint('[SyncSettingsCard] 切换同步服务商失败: $e');
    }
  }

  Future<void> _openCredentialsDialog() async {
    final existingToken = await _syncService.loadToken(_provider);
    final existingGistId = await _syncService.loadGistId(_provider);
    if (!mounted) return;

    final tokenController = TextEditingController(text: existingToken);
    final gistIdController = TextEditingController(text: existingGistId);
    bool obscureToken = true;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('配置 ${_provider.label}'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _provider.tokenHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: tokenController,
                      obscureText: obscureToken,
                      decoration: InputDecoration(
                        labelText: '访问令牌 (Token)',
                        hintText: _provider == GistSyncProvider.github
                            ? 'ghp_...'
                            : 'Gitee 私人令牌',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.key_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureToken
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setDialogState(
                            () => obscureToken = !obscureToken,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: gistIdController,
                      decoration: const InputDecoration(
                        labelText: 'Gist ID（可选）',
                        hintText: '留空则在首次推送时自动创建',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.tag_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('clear'),
                  child: const Text('清除'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('cancel'),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop('save'),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == 'save') {
      await _syncService.saveCredentials(
        provider: _provider,
        token: tokenController.text,
        gistId: gistIdController.text,
      );
      final updated = await _syncService.loadConfig(provider: _provider);
      if (mounted) {
        setState(() => _config = updated);
        _showSnackBar('已保存 ${_provider.label} 同步配置');
      }
    } else if (result == 'clear') {
      await _syncService.clearCredentials(_provider);
      final updated = await _syncService.loadConfig(provider: _provider);
      if (mounted) {
        setState(() => _config = updated);
        _showSnackBar('已清除 ${_provider.label} 配置');
      }
    }

    tokenController.dispose();
    gistIdController.dispose();
  }

  Future<List<Map<String, dynamic>>> _collectLocalPlaylists() async {
    try {
      final registry = ServiceRegistry();
      if (registry.hasService<PlaylistService>('playlist_service')) {
        final service =
            registry.getService<PlaylistService>('playlist_service');
        if (service != null) {
          final items = await service.getUserPlaylists();
          return items
              .map(
                (p) => <String, dynamic>{
                  'id': p.id,
                  'platform': p.platform,
                  'name': p.name,
                  'description': p.description,
                  'imageUrl': p.imageUrl,
                  'totalTracks': p.totalTracks,
                },
              )
              .toList(growable: false);
        }
      }
    } catch (e) {
      debugPrint('[SyncSettingsCard] 读取本地歌单列表失败: $e');
    }
    return <Map<String, dynamic>>[];
  }

  Future<void> _handlePush() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final playlists = await _collectLocalPlaylists();
      final result = await _syncService.pushPlaylists(
        playlists,
        provider: _provider,
      );
      final updated = await _syncService.loadConfig(provider: _provider);
      if (!mounted) return;
      setState(() => _config = updated);
      _showSnackBar(result.message, isError: !result.success);
    } catch (e) {
      debugPrint('[SyncSettingsCard] 推送歌单异常: $e');
      if (mounted) {
        _showSnackBar('推送失败：$e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _handlePull() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final playlists = await _syncService.pullPlaylists(provider: _provider);
      final updated = await _syncService.loadConfig(provider: _provider);
      if (!mounted) return;
      setState(() => _config = updated);
      _showSnackBar('已从 ${_provider.label} 拉取 ${playlists.length} 个歌单');
    } catch (e) {
      debugPrint('[SyncSettingsCard] 拉取歌单异常: $e');
      if (mounted) {
        _showSnackBar('拉取失败：$e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _toggleTvMode(bool enabled) async {
    setState(() => _tvModeEnabled = enabled);
    await TvRemotePlatform.saveEnabled(enabled);
    if (!mounted) return;
    _showSnackBar(
      enabled
          ? '已启用 Android TV 遥控器模式（方向键 + Enter/OK 导航）'
          : '已关闭 Android TV 遥控器模式',
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  _RemoteLibraryStatus _readRemoteLibraryStatus() {
    bool webdavRegistered = false;
    bool webdavConnected = false;
    String webdavUrl = '';
    bool subsonicLoaded = false;

    try {
      final registry = ServiceRegistry();
      if (registry.hasService<WebDavSyncService>('webdav_sync_service')) {
        webdavRegistered = true;
        final service =
            registry.getService<WebDavSyncService>('webdav_sync_service');
        webdavConnected = service?.isConnected ?? false;
        webdavUrl = service?.webDavUrl ?? '';
      }
      subsonicLoaded = registry.hasService<BaseService>('subsonic');
    } catch (e) {
      debugPrint('[SyncSettingsCard] 检查远程曲库状态失败: $e');
    }

    return _RemoteLibraryStatus(
      webdavRegistered: webdavRegistered,
      webdavConnected: webdavConnected,
      webdavUrl: webdavUrl,
      subsonicLoaded: subsonicLoaded,
    );
  }

  String _formatSyncTime(DateTime? dt) {
    if (dt == null) return '尚未同步';
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  String _maskGistId(String id) {
    if (id.isEmpty) return '未创建（首次推送自动生成）';
    if (id.length <= 12) return id;
    return '${id.substring(0, 6)}…${id.substring(id.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardBorderColor = isDark
        ? colorScheme.outlineVariant.withValues(alpha: 0.45)
        : colorScheme.outlineVariant.withValues(alpha: 0.75);
    final innerSurface = isDark
        ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.48)
        : colorScheme.surfaceContainerLowest;

    final remoteStatus = _readRemoteLibraryStatus();
    final hasToken = _config?.hasToken ?? false;
    final gistId = _config?.gistId ?? '';
    final tvHeuristicActive = TvRemotePlatform.isTvMode(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.sync_rounded,
                    color: colorScheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '跨设备同步与远程曲库',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Gist 歌单漫游 · WebDAV / Navidrome · TV 遥控器模式',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: hasToken ? '已配置' : '待配置',
                  tone: hasToken ? _BadgeTone.success : _BadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section 1: GitHub Gist / Gitee Playlist Sync
            _SectionHeader(
              icon: Icons.cloud_sync_rounded,
              title: 'GitHub Gist / Gitee 歌单同步',
              badgeLabel: _provider.label,
              badgeTone: _BadgeTone.accent,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: innerSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorderColor),
              ),
              child: _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<GistSyncProvider>(
                            segments: const [
                              ButtonSegment<GistSyncProvider>(
                                value: GistSyncProvider.github,
                                icon: Icon(Icons.code_rounded, size: 16),
                                label: Text('GitHub Gist'),
                              ),
                              ButtonSegment<GistSyncProvider>(
                                value: GistSyncProvider.gitee,
                                icon: Icon(Icons.storage_rounded, size: 16),
                                label: Text('Gitee'),
                              ),
                            ],
                            selected: <GistSyncProvider>{_provider},
                            onSelectionChanged: (selected) {
                              if (selected.isNotEmpty) {
                                _switchProvider(selected.first);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            _InfoMeta(
                              label: 'Token',
                              value: hasToken ? '已保存' : '未配置',
                              highlighted: hasToken,
                            ),
                            _InfoMeta(
                              label: 'Gist ID',
                              value: _maskGistId(gistId),
                              highlighted: gistId.isNotEmpty,
                            ),
                            _InfoMeta(
                              label: '上次同步',
                              value: _formatSyncTime(_config?.lastSyncedAt),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed:
                                  _isSyncing ? null : _openCredentialsDialog,
                              icon: const Icon(Icons.tune_rounded, size: 17),
                              label: const Text('配置 Token / Gist ID'),
                            ),
                            FilledButton.icon(
                              onPressed: _isSyncing ? null : _handlePush,
                              icon: _isSyncing
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.cloud_upload_outlined,
                                      size: 17,
                                    ),
                              label: const Text('推送歌单'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _isSyncing ? null : _handlePull,
                              icon: const Icon(
                                Icons.cloud_download_outlined,
                                size: 17,
                              ),
                              label: const Text('拉取歌单'),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 16),

            // Section 2: WebDAV / Navidrome Remote Library
            _SectionHeader(
              icon: Icons.dns_rounded,
              title: 'WebDAV / Navidrome 远程曲库',
              badgeLabel: remoteStatus.webdavConnected ||
                      remoteStatus.subsonicLoaded
                  ? '已连接'
                  : '未连接',
              badgeTone: remoteStatus.webdavConnected ||
                      remoteStatus.subsonicLoaded
                  ? _BadgeTone.success
                  : _BadgeTone.neutral,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: innerSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _RemoteChip(
                        icon: Icons.cloud_outlined,
                        label: remoteStatus.webdavConnected
                            ? 'WebDAV 已连接'
                            : remoteStatus.webdavRegistered
                                ? 'WebDAV 就绪'
                                : 'WebDAV 未配置',
                        active: remoteStatus.webdavConnected,
                      ),
                      _RemoteChip(
                        icon: Icons.library_music_outlined,
                        label: remoteStatus.subsonicLoaded
                            ? 'Navidrome / Subsonic 已加载'
                            : 'Navidrome / Subsonic 插件',
                        active: remoteStatus.subsonicLoaded,
                      ),
                    ],
                  ),
                  if (remoteStatus.webdavUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '当前地址：${remoteStatus.webdavUrl}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          try {
                            context.go('/backup-restore');
                          } catch (e) {
                            debugPrint('[SyncSettingsCard] 跳转备份与同步页面失败: $e');
                          }
                        },
                        icon: const Icon(Icons.folder_copy_outlined, size: 17),
                        label: const Text('管理 WebDAV 备份'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          try {
                            context.go('/plugins');
                          } catch (e) {
                            debugPrint('[SyncSettingsCard] 跳转插件中心失败: $e');
                          }
                        },
                        icon: const Icon(Icons.extension_outlined, size: 17),
                        label: const Text('配置 Subsonic 插件'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section 3: Android TV Remote Mode
            _SectionHeader(
              icon: Icons.tv_rounded,
              title: 'Android TV 遥控器模式',
              badgeLabel: _tvModeEnabled
                  ? '已启用'
                  : tvHeuristicActive
                      ? '大屏推荐'
                      : '标准',
              badgeTone: _tvModeEnabled
                  ? _BadgeTone.success
                  : tvHeuristicActive
                      ? _BadgeTone.warning
                      : _BadgeTone.neutral,
            ),
            const SizedBox(height: 8),
            TvFocusableCard(
              onActivate: () => _toggleTvMode(!_tvModeEnabled),
              backgroundColor: innerSurface,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              semanticLabel: 'Android TV 遥控器模式开关',
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.gamepad_rounded,
                      color: colorScheme.primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '方向键聚焦与遥控器确认',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '支持 D-pad 方向键、Tab、Enter/OK 与手柄 A 键触发操作',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch.adaptive(
                    value: _tvModeEnabled,
                    onChanged: _toggleTvMode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemoteLibraryStatus {
  final bool webdavRegistered;
  final bool webdavConnected;
  final String webdavUrl;
  final bool subsonicLoaded;

  const _RemoteLibraryStatus({
    required this.webdavRegistered,
    required this.webdavConnected,
    required this.webdavUrl,
    required this.subsonicLoaded,
  });
}

enum _BadgeTone { success, warning, accent, neutral }

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badgeLabel;
  final _BadgeTone badgeTone;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.badgeLabel,
    required this.badgeTone,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        _StatusBadge(label: badgeLabel, tone: badgeTone),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final _BadgeTone tone;

  const _StatusBadge({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final Color fg;
    final Color bg;
    switch (tone) {
      case _BadgeTone.success:
        fg = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
        bg = fg.withValues(alpha: isDark ? 0.16 : 0.12);
        break;
      case _BadgeTone.warning:
        fg = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
        bg = fg.withValues(alpha: isDark ? 0.16 : 0.12);
        break;
      case _BadgeTone.accent:
        fg = isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA);
        bg = fg.withValues(alpha: isDark ? 0.18 : 0.12);
        break;
      case _BadgeTone.neutral:
        fg = colorScheme.onSurfaceVariant;
        bg = colorScheme.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.65 : 0.85,
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _InfoMeta extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;

  const _InfoMeta({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelSmall?.copyWith(
            color: highlighted ? colorScheme.primary : colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RemoteChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _RemoteChip({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final fg = active
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : colorScheme.onSurfaceVariant;
    final bg = active
        ? fg.withValues(alpha: isDark ? 0.16 : 0.1)
        : colorScheme.surfaceContainerHighest.withValues(
            alpha: isDark ? 0.5 : 0.65,
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active
              ? fg.withValues(alpha: 0.4)
              : colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: active ? fg : colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
