import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';

/// 插件化上报与集成宿主设置卡片
///
/// 明确区分：
/// 1. OS 原生系统媒体控制（内置系统桥接：SMTC / MPRIS / NowPlaying / MediaStyle / MediaSession）
/// 2. 外部插件驱动的上报与刮削（Last.fm / ListenBrainz / Discord RPC / 元信息刮削 — 仅通过 JS 插件加载，不内置于核心）
class ScrobblerSettings extends ConsumerWidget {
  const ScrobblerSettings({super.key});

  bool _isServiceRegistered(String name) {
    try {
      return ServiceRegistry().hasService<BaseService>(name);
    } catch (e) {
      debugPrint('[ScrobblerSettings] 检查服务 "$name" 状态失败: $e');
      return false;
    }
  }

  _SystemMediaInfo _detectSystemMediaInfo() {
    if (kIsWeb) {
      return const _SystemMediaInfo(
        platformLabel: 'Web',
        protocolName: 'MediaSession API',
        description: '浏览器媒体键与系统浮窗播放控制（内置原生桥接）',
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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final prefsState = ref.watch(userPreferencesProvider).value;
    final mediaKeyEnabled = prefsState?.mediaKeyControl ?? true;
    final systemMedia = _detectSystemMediaInfo();

    final lastfmLoaded = _isServiceRegistered('lastfm');
    final listenbrainzLoaded = _isServiceRegistered('listenbrainz');
    final discordLoaded = _isServiceRegistered('discord_rpc');
    final scraperLoaded = _isServiceRegistered('metadata_scraper');
    final hasHostManager = _isServiceRegistered('scrobbler_manager');

    final loadedCount = [
      lastfmLoaded,
      listenbrainzLoaded,
      discordLoaded,
      scraperLoaded,
    ].where((v) => v).length;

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
                    Icons.extension_rounded,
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
                        '插件化上报与集成',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Scrobbler & Scraper Plugins · 按需安装，零核心内置',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: hasHostManager ? '宿主就绪' : '轻量模式',
                  tone: hasHostManager ? _BadgeTone.success : _BadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section 1: Built-in OS Native System Media Controls
            const _SectionLabel(
              icon: Icons.devices_rounded,
              title: 'OS 原生系统媒体控制',
              badgeLabel: '内置桥接',
              badgeTone: _BadgeTone.success,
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
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          systemMedia.icon,
                          color: colorScheme.primary,
                          size: 19,
                        ),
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
                                  '${systemMedia.platformLabel} · ${systemMedia.protocolName}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                _StatusBadge(
                                  label: mediaKeyEnabled ? '已启用' : '已暂停',
                                  tone: mediaKeyEnabled
                                      ? _BadgeTone.success
                                      : _BadgeTone.neutral,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              systemMedia.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch.adaptive(
                        value: mediaKeyEnabled,
                        onChanged: (v) async {
                          try {
                            await ref
                                .read(userPreferencesProvider.notifier)
                                .setMediaKeyControl(v);
                          } catch (e) {
                            debugPrint(
                              '[ScrobblerSettings] 更新系统媒体控制开关失败: $e',
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    height: 1,
                    color: cardBorderColor.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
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
                      const _ProtocolChip(
                        label: 'MediaSession',
                        active: kIsWeb,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section 2: External Plugin-Driven Scrobblers & Scrapers
            _SectionLabel(
              icon: Icons.javascript_rounded,
              title: '外部插件驱动的上报与刮削',
              badgeLabel: loadedCount > 0 ? '已加载 $loadedCount' : '未安装插件',
              badgeTone:
                  loadedCount > 0 ? _BadgeTone.accent : _BadgeTone.warning,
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
                  Text(
                    'Last.fm、ListenBrainz、Discord Rich Presence 与元信息/封面刮削均通过 QuickJS 沙盒插件按需加载，不会硬编码在核心系统中。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PluginStatusChip(
                        icon: Icons.album_rounded,
                        label: 'Last.fm',
                        color: const Color(0xFFD51007),
                        loaded: lastfmLoaded,
                      ),
                      _PluginStatusChip(
                        icon: Icons.graphic_eq_rounded,
                        label: 'ListenBrainz',
                        color: const Color(0xFFEB743B),
                        loaded: listenbrainzLoaded,
                      ),
                      _PluginStatusChip(
                        icon: Icons.headset_mic_rounded,
                        label: 'Discord RPC',
                        color: const Color(0xFF5865F2),
                        loaded: discordLoaded,
                      ),
                      _PluginStatusChip(
                        icon: Icons.auto_fix_high_rounded,
                        label: '元信息刮削',
                        color: const Color(0xFF0EA5E9),
                        loaded: scraperLoaded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        try {
                          context.go('/plugins');
                        } catch (e) {
                          debugPrint('[ScrobblerSettings] 跳转插件中心失败: $e');
                        }
                      },
                      icon: const Icon(Icons.storefront_outlined, size: 18),
                      label: const Text('前往插件中心安装 / 管理'),
                    ),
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

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badgeLabel;
  final _BadgeTone badgeTone;

  const _SectionLabel({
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

class _PluginStatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool loaded;

  const _PluginStatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.loaded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final statusColor = loaded
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: loaded
            ? color.withValues(alpha: isDark ? 0.18 : 0.1)
            : colorScheme.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.5 : 0.65,
              ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: loaded
              ? color.withValues(alpha: 0.45)
              : colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: loaded ? color : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            loaded ? '已加载' : '插件',
            style: theme.textTheme.labelSmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
              fontSize: 10.5,
            ),
          ),
        ],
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
    final fg = active
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;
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
