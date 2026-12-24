import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/core/services/scrobbler_manager.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/scrobbler/plugins/lastfm_scrobbler.dart';
import 'package:pyro_music/features/scrobbler/plugins/listenbrainz_scrobbler.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 生态集成与听歌上报中心设置卡片
class ScrobblerSettings extends ConsumerStatefulWidget {
  const ScrobblerSettings({super.key});

  @override
  ConsumerState<ScrobblerSettings> createState() => _ScrobblerSettingsState();
}

class _ScrobblerSettingsState extends ConsumerState<ScrobblerSettings> {
  static const _kLastfmUsernameKey = 'integration_lastfm_username';
  static const _kLastfmEnabledKey = 'integration_lastfm_enabled';
  static const _kListenbrainzTokenKey = 'integration_listenbrainz_token';
  static const _kListenbrainzEnabledKey = 'integration_listenbrainz_enabled';
  static const _kDiscordEnabledKey = 'integration_discord_enabled';
  static const _kDiscordShowArtworkKey = 'integration_discord_show_artwork';
  static const _kDiscordShowButtonKey = 'integration_discord_show_button';

  bool _loaded = false;

  // Last.fm
  bool _lastfmEnabled = false;
  String? _lastfmUsername;
  bool _lastfmServiceAuth = false;

  // ListenBrainz
  bool _listenbrainzEnabled = false;
  String _listenbrainzToken = '';
  bool _listenbrainzServiceAuth = false;

  // Discord Rich Presence
  bool _discordEnabled = false;
  bool _discordShowArtwork = true;
  bool _discordShowButton = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  LastfmScrobbler? _getLastfmService() {
    try {
      return ServiceRegistry().getService<LastfmScrobbler>('lastfm');
    } catch (e) {
      debugPrint('ScrobblerSettings: Last.fm 服务未就绪: $e');
      return null;
    }
  }

  ListenbrainzScrobbler? _getListenbrainzService() {
    try {
      return ServiceRegistry()
          .getService<ListenbrainzScrobbler>('listenbrainz');
    } catch (e) {
      debugPrint('ScrobblerSettings: ListenBrainz 服务未就绪: $e');
      return null;
    }
  }

  ScrobblerManager? _getScrobblerManager() {
    try {
      return ServiceRegistry().getService<ScrobblerManager>('scrobbler_manager');
    } catch (e) {
      debugPrint('ScrobblerSettings: ScrobblerManager 服务未就绪: $e');
      return null;
    }
  }

  Future<void> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastfm = _getLastfmService();
      final listenbrainz = _getListenbrainzService();

      String? serviceUsername;
      if (lastfm != null) {
        try {
          final cfg = lastfm.getConfig();
          final raw = cfg['username'];
          if (raw is String && raw.trim().isNotEmpty) {
            serviceUsername = raw.trim();
          }
        } catch (e) {
          debugPrint('ScrobblerSettings: 读取 Last.fm 配置失败: $e');
        }
      }

      if (!mounted) return;
      setState(() {
        _lastfmEnabled =
            prefs.getBool(_kLastfmEnabledKey) ?? (lastfm?.isEnabled ?? false);
        _lastfmUsername = serviceUsername ?? prefs.getString(_kLastfmUsernameKey);
        _lastfmServiceAuth = lastfm?.isAuthenticated ?? false;

        _listenbrainzEnabled = prefs.getBool(_kListenbrainzEnabledKey) ??
            (listenbrainz?.isEnabled ?? false);
        _listenbrainzToken = prefs.getString(_kListenbrainzTokenKey) ?? '';
        _listenbrainzServiceAuth = listenbrainz?.isAuthenticated ?? false;

        _discordEnabled = prefs.getBool(_kDiscordEnabledKey) ?? false;
        _discordShowArtwork = prefs.getBool(_kDiscordShowArtworkKey) ?? true;
        _discordShowButton = prefs.getBool(_kDiscordShowButtonKey) ?? true;
        _loaded = true;
      });
    } catch (e) {
      debugPrint('ScrobblerSettings: 加载集成设置失败: $e');
      if (mounted) {
        setState(() => _loaded = true);
      }
    }
  }

  bool get _isLastfmConnected =>
      _lastfmServiceAuth ||
      (_lastfmUsername != null && _lastfmUsername!.trim().isNotEmpty);

  bool get _isListenbrainzConfigured =>
      _listenbrainzServiceAuth || _listenbrainzToken.trim().isNotEmpty;

  Future<void> _setLastfmEnabled(bool value) async {
    setState(() => _lastfmEnabled = value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kLastfmEnabledKey, value);
      await ref
          .read(userPreferencesProvider.notifier)
          .setScrobblerEnabled('lastfm', value);
    } catch (e) {
      debugPrint('ScrobblerSettings: 保存 Last.fm 开关失败: $e');
    }

    try {
      final service = _getLastfmService();
      await service?.setEnabled(value);
    } catch (e) {
      debugPrint('ScrobblerSettings: 同步 Last.fm 服务状态失败: $e');
    }
  }

  Future<void> _setListenbrainzEnabled(bool value) async {
    setState(() => _listenbrainzEnabled = value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kListenbrainzEnabledKey, value);
      await ref
          .read(userPreferencesProvider.notifier)
          .setScrobblerEnabled('listenbrainz', value);
    } catch (e) {
      debugPrint('ScrobblerSettings: 保存 ListenBrainz 开关失败: $e');
    }

    try {
      final service = _getListenbrainzService();
      await service?.setEnabled(value);
    } catch (e) {
      debugPrint('ScrobblerSettings: 同步 ListenBrainz 服务状态失败: $e');
    }
  }

  Future<void> _setDiscordPref(String key, bool value) async {
    setState(() {
      if (key == _kDiscordEnabledKey) {
        _discordEnabled = value;
      } else if (key == _kDiscordShowArtworkKey) {
        _discordShowArtwork = value;
      } else if (key == _kDiscordShowButtonKey) {
        _discordShowButton = value;
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint('ScrobblerSettings: 保存 Discord RPC 设置失败 ($key): $e');
    }
  }

  Future<void> _showLastfmConfigDialog() async {
    final usernameController = TextEditingController(text: _lastfmUsername ?? '');
    final service = _getLastfmService();
    final hasService = service != null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD51007).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.album_rounded,
                  color: Color(0xFFD51007),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('Last.fm Scrobbling 配置')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '上报阈值规则：单曲播放达到 50% 时长或连续播放满 4 分钟（取较早者）时自动记录一次 Scrobble。',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: 'Last.fm 用户名（显示备注）',
                    hintText: '例如：music_lover',
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hasService
                      ? (_lastfmServiceAuth
                          ? '当前状态：已通过 Last.fm OAuth 授权连接。'
                          : '当前状态：点击下方「前往授权」可在浏览器完成 Last.fm OAuth 登录。')
                      : '提示：当前环境未注册 Last.fm 后台服务，配置将保存在本地等待下次启动同步。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (_isLastfmConnected)
              TextButton(
                onPressed: () async {
                  try {
                    await service?.logout();
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove(_kLastfmUsernameKey);
                    if (!mounted) return;
                    setState(() {
                      _lastfmUsername = null;
                      _lastfmServiceAuth = false;
                    });
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    _showSnack('已断开 Last.fm 账号');
                  } catch (e) {
                    debugPrint('ScrobblerSettings: Last.fm 登出失败: $e');
                  }
                },
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                child: const Text('断开连接'),
              ),
            if (hasService && !_lastfmServiceAuth)
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await service.authenticate();
                  } catch (e) {
                    debugPrint('ScrobblerSettings: Last.fm 授权启动失败: $e');
                    _showSnack('无法打开 Last.fm 授权页面');
                  }
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('前往授权'),
              ),
            FilledButton(
              onPressed: () async {
                final name = usernameController.text.trim();
                try {
                  final prefs = await SharedPreferences.getInstance();
                  if (name.isEmpty) {
                    await prefs.remove(_kLastfmUsernameKey);
                  } else {
                    await prefs.setString(_kLastfmUsernameKey, name);
                  }
                  if (!mounted) return;
                  setState(() {
                    _lastfmUsername = name.isEmpty ? null : name;
                  });
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  _showSnack('已保存 Last.fm 配置');
                } catch (e) {
                  debugPrint('ScrobblerSettings: 保存 Last.fm 配置失败: $e');
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
    usernameController.dispose();
  }

  Future<void> _showListenbrainzConfigDialog() async {
    final tokenController = TextEditingController(text: _listenbrainzToken);
    bool obscure = true;
    final service = _getListenbrainzService();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final theme = Theme.of(ctx);
            final colorScheme = theme.colorScheme;
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEB743B).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: Color(0xFFEB743B),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('ListenBrainz 配置')),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '在 listenbrainz.org/settings/ 获取您的 User Token，填入后即可实时同步正在播放与听歌历史。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: tokenController,
                      obscureText: obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: 'User Token',
                        hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
                        prefixIcon: const Icon(Icons.key_rounded),
                        suffixIcon: IconButton(
                          tooltip: obscure ? '显示 Token' : '隐藏 Token',
                          icon: Icon(
                            obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setDialogState(() => obscure = !obscure),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    if (service == null) ...[
                      const SizedBox(height: 10),
                      Text(
                        '提示：当前未检测到已注册的 ListenBrainz 插件实例，Token 将安全保存于本地偏好中。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                if (_isListenbrainzConfigured)
                  TextButton(
                    onPressed: () async {
                      try {
                        await service?.logout();
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove(_kListenbrainzTokenKey);
                        if (!mounted) return;
                        setState(() {
                          _listenbrainzToken = '';
                          _listenbrainzServiceAuth = false;
                        });
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        _showSnack('已清除 ListenBrainz Token');
                      } catch (e) {
                        debugPrint('ScrobblerSettings: 清除 Token 失败: $e');
                      }
                    },
                    style:
                        TextButton.styleFrom(foregroundColor: colorScheme.error),
                    child: const Text('清除 Token'),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () async {
                    final token = tokenController.text.trim();
                    try {
                      final prefs = await SharedPreferences.getInstance();
                      if (token.isEmpty) {
                        await prefs.remove(_kListenbrainzTokenKey);
                        await service?.logout();
                      } else {
                        await prefs.setString(_kListenbrainzTokenKey, token);
                        await service?.setUserToken(token);
                      }
                      if (!mounted) return;
                      setState(() {
                        _listenbrainzToken = token;
                        _listenbrainzServiceAuth =
                            service?.isAuthenticated ?? false;
                      });
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      _showSnack(
                        token.isEmpty
                            ? '已清除 ListenBrainz Token'
                            : '已保存 ListenBrainz Token',
                      );
                    } catch (e) {
                      debugPrint('ScrobblerSettings: 保存 Token 失败: $e');
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
    tokenController.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  _SystemMediaInfo _detectSystemMediaInfo() {
    if (kIsWeb) {
      return const _SystemMediaInfo(
        platformLabel: 'Web',
        protocolName: 'MediaSession API',
        description: '浏览器媒体键与系统浮窗播放控制',
        icon: Icons.public_rounded,
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return const _SystemMediaInfo(
          platformLabel: 'Windows',
          protocolName: 'SMTC',
          description: 'System Media Transport Controls · 系统媒体控制面板',
          icon: Icons.desktop_windows_rounded,
        );
      case TargetPlatform.linux:
        return const _SystemMediaInfo(
          platformLabel: 'Linux',
          protocolName: 'MPRIS',
          description: 'D-Bus MPRIS2 · 桌面媒体控制与通知栏',
          icon: Icons.computer_rounded,
        );
      case TargetPlatform.macOS:
        return const _SystemMediaInfo(
          platformLabel: 'macOS',
          protocolName: 'NowPlaying',
          description: 'MPNowPlayingInfoCenter · 菜单栏与媒体键',
          icon: Icons.laptop_mac_rounded,
        );
      case TargetPlatform.iOS:
        return const _SystemMediaInfo(
          platformLabel: 'iOS',
          protocolName: 'NowPlaying',
          description: '锁屏卡片、灵动岛与控制中心联动',
          icon: Icons.phone_iphone_rounded,
        );
      case TargetPlatform.android:
        return const _SystemMediaInfo(
          platformLabel: 'Android',
          protocolName: 'MediaStyle',
          description: 'MediaSession 通知栏与蓝牙线控',
          icon: Icons.phone_android_rounded,
        );
      case TargetPlatform.fuchsia:
        return const _SystemMediaInfo(
          platformLabel: 'Fuchsia',
          protocolName: 'MediaSession',
          description: '系统级媒体会话控制',
          icon: Icons.devices_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final prefsState = ref.watch(userPreferencesProvider).value;
    final mediaKeyEnabled = prefsState?.mediaKeyControl ?? true;
    final systemMedia = _detectSystemMediaInfo();
    final hasScrobblerManager = _getScrobblerManager() != null;

    final effectiveLastfmEnabled =
        prefsState?.scrobblerEnabledStates['lastfm'] ?? _lastfmEnabled;
    final effectiveListenbrainzEnabled =
        prefsState?.scrobblerEnabledStates['listenbrainz'] ??
            _listenbrainzEnabled;

    final cardBorderColor = isDark
        ? colorScheme.outlineVariant.withValues(alpha: 0.45)
        : colorScheme.outlineVariant.withValues(alpha: 0.75);
    final innerSurface = isDark
        ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.48)
        : colorScheme.surfaceContainerLowest;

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
                    Icons.hub_rounded,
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
                        '生态集成与听歌上报中心',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '同步听歌记录、桌面状态与系统媒体控制',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: hasScrobblerManager ? '服务就绪' : '本地模式',
                  tone: hasScrobblerManager
                      ? _BadgeTone.success
                      : _BadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else ...[
              // 1. Last.fm Scrobbling
              _IntegrationTile(
                backgroundColor: innerSurface,
                borderColor: cardBorderColor,
                icon: Icons.album_rounded,
                iconColor: const Color(0xFFD51007),
                title: 'Last.fm Scrobbling',
                badge: _StatusBadge(
                  label: !effectiveLastfmEnabled
                      ? '已停用'
                      : (_isLastfmConnected
                          ? (_lastfmUsername != null &&
                                  _lastfmUsername!.isNotEmpty
                              ? '已连接 · $_lastfmUsername'
                              : '已连接')
                          : '未连接'),
                  tone: !effectiveLastfmEnabled
                      ? _BadgeTone.neutral
                      : (_isLastfmConnected
                          ? _BadgeTone.success
                          : _BadgeTone.warning),
                ),
                subtitle: '上报阈值：播放达 50% 或 4 分钟自动上报',
                trailing: Switch.adaptive(
                  value: effectiveLastfmEnabled,
                  onChanged: _setLastfmEnabled,
                ),
                footer: Row(
                  children: [
                    const _InfoPill(
                      icon: Icons.timer_outlined,
                      text: '50% / 4分钟',
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _showLastfmConfigDialog,
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: Text(_isLastfmConnected ? '管理账号' : '配置 / 登录'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 2. ListenBrainz
              _IntegrationTile(
                backgroundColor: innerSurface,
                borderColor: cardBorderColor,
                icon: Icons.graphic_eq_rounded,
                iconColor: const Color(0xFFEB743B),
                title: 'ListenBrainz',
                badge: _StatusBadge(
                  label: !effectiveListenbrainzEnabled
                      ? '已停用'
                      : (_isListenbrainzConfigured ? 'Token 已配置' : '未配置'),
                  tone: !effectiveListenbrainzEnabled
                      ? _BadgeTone.neutral
                      : (_isListenbrainzConfigured
                          ? _BadgeTone.success
                          : _BadgeTone.warning),
                ),
                subtitle: '开源听歌记录平台 · 支持 User Token 直连',
                trailing: Switch.adaptive(
                  value: effectiveListenbrainzEnabled,
                  onChanged: _setListenbrainzEnabled,
                ),
                footer: Row(
                  children: [
                    _InfoPill(
                      icon: Icons.key_rounded,
                      text: _isListenbrainzConfigured ? 'Token 已保存' : '需要 Token',
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _showListenbrainzConfigDialog,
                      icon: const Icon(Icons.vpn_key_outlined, size: 16),
                      label: Text(
                        _isListenbrainzConfigured ? '更新 Token' : '输入 Token',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 3. Discord Rich Presence
              _IntegrationTile(
                backgroundColor: innerSurface,
                borderColor: cardBorderColor,
                icon: Icons.headset_mic_rounded,
                iconColor: const Color(0xFF5865F2),
                title: 'Discord Rich Presence',
                badge: _StatusBadge(
                  label: _discordEnabled ? '已启用' : '已停用',
                  tone: _discordEnabled
                      ? _BadgeTone.accent
                      : _BadgeTone.neutral,
                ),
                subtitle: '在 Discord 个人资料中实时展示当前播放曲目',
                trailing: Switch.adaptive(
                  value: _discordEnabled,
                  onChanged: (v) => _setDiscordPref(_kDiscordEnabledKey, v),
                ),
                footer: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_discordEnabled) ...[
                        _SubToggleRow(
                          icon: Icons.image_outlined,
                          label: '显示专辑封面',
                          value: _discordShowArtwork,
                          onChanged: (v) =>
                              _setDiscordPref(_kDiscordShowArtworkKey, v),
                        ),
                        const SizedBox(height: 4),
                        _SubToggleRow(
                          icon: Icons.smart_button_rounded,
                          label: '显示 Listening 按钮',
                          value: _discordShowButton,
                          onChanged: (v) =>
                              _setDiscordPref(_kDiscordShowButtonKey, v),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _DiscordPreviewBar(
                        enabled: _discordEnabled,
                        showArtwork: _discordShowArtwork,
                        showButton: _discordShowButton,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 4. System Media Controls
              _IntegrationTile(
                backgroundColor: innerSurface,
                borderColor: cardBorderColor,
                icon: systemMedia.icon,
                iconColor: colorScheme.primary,
                title: '系统媒体控制 (${systemMedia.protocolName})',
                badge: _StatusBadge(
                  label: mediaKeyEnabled
                      ? '${systemMedia.platformLabel} · 已集成'
                      : '已暂停',
                  tone: mediaKeyEnabled
                      ? _BadgeTone.success
                      : _BadgeTone.neutral,
                ),
                subtitle: systemMedia.description,
                trailing: Switch.adaptive(
                  value: mediaKeyEnabled,
                  onChanged: (v) async {
                    try {
                      await ref
                          .read(userPreferencesProvider.notifier)
                          .setMediaKeyControl(v);
                    } catch (e) {
                      debugPrint('ScrobblerSettings: 更新系统媒体控制开关失败: $e');
                    }
                  },
                ),
                footer: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _ProtocolChip(
                      label: 'SMTC',
                      active: !kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.windows,
                    ),
                    _ProtocolChip(
                      label: 'MPRIS',
                      active: !kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.linux,
                    ),
                    _ProtocolChip(
                      label: 'NowPlaying',
                      active: !kIsWeb &&
                          (defaultTargetPlatform == TargetPlatform.macOS ||
                              defaultTargetPlatform == TargetPlatform.iOS),
                    ),
                    _ProtocolChip(
                      label: 'MediaStyle',
                      active: !kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.android,
                    ),
                    if (kIsWeb)
                      const _ProtocolChip(label: 'MediaSession', active: true),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SystemMediaInfo {
  final String platformLabel;
  final String protocolName;
  final String description;
  final IconData icon;

  const _SystemMediaInfo({
    required this.platformLabel,
    required this.protocolName,
    required this.description,
    required this.icon,
  });
}

enum _BadgeTone { success, warning, accent, neutral }

class _StatusBadge extends StatelessWidget {
  final String label;
  final _BadgeTone tone;

  const _StatusBadge({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    Color fg;
    Color bg;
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

class _IntegrationTile extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget badge;
  final String subtitle;
  final Widget trailing;
  final Widget? footer;

  const _IntegrationTile({
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.trailing,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        badge,
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: borderColor.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 10),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SubToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Transform.scale(
              scale: 0.84,
              child: Switch.adaptive(
                value: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscordPreviewBar extends StatelessWidget {
  final bool enabled;
  final bool showArtwork;
  final bool showButton;

  const _DiscordPreviewBar({
    required this.enabled,
    required this.showArtwork,
    required this.showButton,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark
        ? const Color(0xFF1E1F22)
        : const Color(0xFFF2F3F5);
    final borderColor = enabled
        ? const Color(0xFF5865F2).withValues(alpha: isDark ? 0.5 : 0.45)
        : theme.colorScheme.outlineVariant;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E1F22);
    final secondaryText =
        isDark ? const Color(0xFFB5BAC1) : const Color(0xFF4E5058);

    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            if (showArtwork) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5865F2), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enabled ? '正在收听 Musicoly' : 'Discord 状态预览（未启用）',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '夜曲 · 周杰伦',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (showButton) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF383A40)
                      : const Color(0xFFE3E5E8),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Listening',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProtocolChip extends StatelessWidget {
  final String label;
  final bool active;

  const _ProtocolChip({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fg = active ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant;
    final bg = active
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.55);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active
              ? colorScheme.primary.withValues(alpha: 0.4)
              : colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active) ...[
            Icon(Icons.check_circle_rounded, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
