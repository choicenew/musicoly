import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/core/models/playback_state.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/core/services/desktop_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/favorites/providers/favorites_provider.dart';
import 'package:pyro_music/features/player/presentation/widgets/audio_effects_dialog.dart';
import 'package:pyro_music/features/player/presentation/widgets/player_queue_sheet.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/presentation/widgets/player/side_queue_lyrics_drawer.dart';

/// Persistent adaptive Mini-Player bar.
///
/// Desktop (>= 840px): Sleek frosted docked bottom bar (~76px) with 3-zone
/// layout inspired by YesPlayMusic / Feishin / Spotube.
/// Mobile (< 840px): Compact floating pill (~64px) with swipe gestures and
/// layout-accurate hairline progress bar inspired by Metrolist.
class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  static const double _desktopBreakpoint = 840.0;
  static const double _desktopBarHeight = 76.0;
  static const double _mobileBarHeight = 64.0;

  double _verticalDragOffset = 0.0;
  double _horizontalDragAccum = 0.0;
  double? _seekPreviewMs;
  double _lastNonZeroVolume = 0.8;
  bool _artworkHovered = false;

  bool get _useSideDrawer =>
      MediaQuery.sizeOf(context).width >= kSideDrawerDesktopBreakpoint;

  void _openFullPlayer() {
    debugPrint('[MiniPlayer] Opening full player');
    context.push(RouteTokens.player);
  }

  void _toggleLyrics() {
    if (_useSideDrawer) {
      debugPrint('[MiniPlayer] Toggling lyrics side drawer');
      ref.read(sideDrawerModeProvider.notifier).toggle(SideDrawerMode.lyrics);
      return;
    }
    final currentPath = GoRouterState.of(context).uri.path;
    if (currentPath.startsWith(RouteTokens.lyrics)) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteTokens.home);
      }
      return;
    }
    debugPrint('[MiniPlayer] Opening lyrics stage');
    context.push(RouteTokens.lyrics);
  }

  void _openQueueSheet() {
    if (_useSideDrawer) {
      debugPrint('[MiniPlayer] Toggling queue side drawer');
      ref.read(sideDrawerModeProvider.notifier).toggle(SideDrawerMode.queue);
      return;
    }
    debugPrint('[MiniPlayer] Opening playback queue sheet');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FractionallySizedBox(
        heightFactor: 0.72,
        child: PlayerQueueSheet(),
      ),
    );
  }

  void _openEqualizer() {
    debugPrint('[MiniPlayer] Opening audio effects dialog');
    showDialog<void>(
      context: context,
      builder: (_) => const AudioEffectsDialog(),
    );
  }

  Future<void> _openMiniOrCarMode() async {
    final desktopService =
        ServiceRegistry().getService<DesktopService>('desktop_service');
    if (desktopService != null) {
      debugPrint('[MiniPlayer] Toggling desktop mini-player window');
      await desktopService.toggleMiniPlayer();
      return;
    }
    debugPrint('[MiniPlayer] Navigating to car mode');
    if (mounted) {
      context.push(RouteTokens.carMode);
    }
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    setState(() {
      _verticalDragOffset = (_verticalDragOffset - delta).clamp(0.0, 120.0);
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_verticalDragOffset > 70 || velocity < -450) {
      _openFullPlayer();
    }
    setState(() => _verticalDragOffset = 0.0);
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    _horizontalDragAccum += details.primaryDelta ?? 0;
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final notifier = ref.read(playerStateProvider.notifier);
    if (_horizontalDragAccum < -60 || velocity < -500) {
      debugPrint('[MiniPlayer] Swipe next track');
      notifier.next();
    } else if (_horizontalDragAccum > 60 || velocity > 500) {
      debugPrint('[MiniPlayer] Swipe previous track');
      notifier.previous();
    }
    _horizontalDragAccum = 0.0;
  }

  Future<void> _toggleFavorite(String trackId) async {
    debugPrint('[MiniPlayer] Toggling favorite for track: $trackId');
    await ref.read(favoritesProvider.notifier).toggleFavorite(trackId);
  }

  void _toggleMute(double currentVolume) {
    final notifier = ref.read(playbackStateProvider.notifier);
    if (currentVolume > 0.01) {
      _lastNonZeroVolume = currentVolume;
      notifier.setVolume(0.0);
    } else {
      notifier.setVolume(_lastNonZeroVolume.clamp(0.1, 1.0));
    }
  }

  String _formatDuration(int ms) {
    if (ms <= 0) return '00:00';
    final totalSeconds = ms ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:${two(minutes)}:${two(seconds)}';
    }
    return '${two(minutes)}:${two(seconds)}';
  }

  IconData _volumeIcon(double volume) {
    if (volume <= 0.01) return Icons.volume_off_rounded;
    if (volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  IconData _repeatIcon(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.one:
        return Icons.repeat_one_rounded;
      case RepeatMode.all:
      case RepeatMode.off:
        return Icons.repeat_rounded;
    }
  }

  String _repeatTooltip(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return '顺序播放';
      case RepeatMode.all:
        return '列表循环';
      case RepeatMode.one:
        return '单曲循环';
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerStateProvider);
    final track = playerState.currentTrack;

    if (track == null) return const SizedBox.shrink();

    final playbackState = ref.watch(playbackStateProvider);
    final favoritesState = ref.watch(favoritesProvider);
    final isFavorite =
        favoritesState.favoriteTracks.any((t) => t.id == track.id);

    final durationMs = playbackState.duration.inMilliseconds > 0
        ? playbackState.duration.inMilliseconds
        : track.durationMs;
    final positionMs = _seekPreviewMs?.round() ??
        (playbackState.position.inMilliseconds > 0
            ? playbackState.position.inMilliseconds
            : playerState.position);
    final clampedPosMs =
        durationMs > 0 ? positionMs.clamp(0, durationMs) : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _desktopBreakpoint) {
          return _buildDesktopBar(
            context: context,
            track: track,
            playerState: playerState,
            playbackState: playbackState,
            isFavorite: isFavorite,
            positionMs: clampedPosMs,
            durationMs: durationMs,
            availableWidth: constraints.maxWidth,
          );
        }
        return _buildMobilePill(
          context: context,
          track: track,
          playerState: playerState,
          isFavorite: isFavorite,
          positionMs: clampedPosMs,
          durationMs: durationMs,
        );
      },
    );
  }

  Widget _buildDesktopBar({
    required BuildContext context,
    required TrackModel track,
    required PlayerState playerState,
    required PlaybackStateData playbackState,
    required bool isFavorite,
    required int positionMs,
    required int durationMs,
    required double availableWidth,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final currentPath = GoRouterState.of(context).uri.path;
    final drawerMode = ref.watch(sideDrawerModeProvider);
    final isLyricsOpen = currentPath.startsWith(RouteTokens.lyrics) ||
        (_useSideDrawer && drawerMode == SideDrawerMode.lyrics);
    final isQueueOpen = _useSideDrawer && drawerMode == SideDrawerMode.queue;
    final isCompactDesktop = availableWidth < 1020;

    final progress =
        durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;
    final volume = playbackState.volume.clamp(0.0, 1.0);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: _desktopBarHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: isDark ? 0.82 : 0.90),
            border: Border(
              top: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Left zone: Artwork + Track info + Like button
              Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Row(
                      children: [
                        _buildArtwork(
                          track: track,
                          size: 48,
                          borderRadius: 8,
                          enableHoverExpand: true,
                          colorScheme: colorScheme,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: _openFullPlayer,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    track.artistNames.isNotEmpty
                                        ? track.artistNames.join(', ')
                                        : '未知艺术家',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      color: colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.78),
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _MiniIconButton(
                          icon: isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? colorScheme.error
                              : colorScheme.onSurfaceVariant,
                          tooltip: isFavorite ? '取消喜欢' : '喜欢',
                          onPressed: () => _toggleFavorite(track.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Center zone: Transport controls + Thin seek slider with timestamps
              Expanded(
                flex: 4,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _MiniIconButton(
                            icon: Icons.shuffle_rounded,
                            size: 18,
                            color: playbackState.shuffleMode
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                            tooltip: playbackState.shuffleMode
                                ? '关闭随机播放'
                                : '开启随机播放',
                            onPressed: () => ref
                                .read(playbackStateProvider.notifier)
                                .toggleShuffle(),
                          ),
                          const SizedBox(width: 6),
                          _MiniIconButton(
                            icon: Icons.skip_previous_rounded,
                            size: 24,
                            color: colorScheme.onSurface,
                            tooltip: '上一首',
                            onPressed: () => ref
                                .read(playerStateProvider.notifier)
                                .previous(),
                          ),
                          const SizedBox(width: 10),
                          _PlayPauseButton(
                            isPlaying: playerState.isPlaying,
                            isLoading: playerState.isLoading,
                            size: 38,
                            onPressed: () {
                              final notifier =
                                  ref.read(playerStateProvider.notifier);
                              if (playerState.isPlaying) {
                                notifier.pause();
                              } else {
                                notifier.resume();
                              }
                            },
                          ),
                          const SizedBox(width: 10),
                          _MiniIconButton(
                            icon: Icons.skip_next_rounded,
                            size: 24,
                            color: colorScheme.onSurface,
                            tooltip: '下一首',
                            onPressed: () =>
                                ref.read(playerStateProvider.notifier).next(),
                          ),
                          const SizedBox(width: 6),
                          _MiniIconButton(
                            icon: _repeatIcon(playbackState.repeatMode),
                            size: 18,
                            color: playbackState.repeatMode != RepeatMode.off
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                            tooltip: _repeatTooltip(playbackState.repeatMode),
                            onPressed: () => ref
                                .read(playbackStateProvider.notifier)
                                .toggleRepeatMode(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          SizedBox(
                            width: 38,
                            child: Text(
                              _formatDuration(positionMs),
                              textAlign: TextAlign.right,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 2.5,
                                activeTrackColor: colorScheme.primary,
                                inactiveTrackColor: colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.2),
                                thumbColor: colorScheme.primary,
                                overlayColor:
                                    colorScheme.primary.withValues(alpha: 0.14),
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 5,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 11,
                                ),
                                trackShape: const RoundedRectSliderTrackShape(),
                              ),
                              child: SizedBox(
                                height: 18,
                                child: Slider(
                                  value: progress,
                                  onChanged: durationMs > 0
                                      ? (value) {
                                          setState(() {
                                            _seekPreviewMs = value * durationMs;
                                          });
                                        }
                                      : null,
                                  onChangeEnd: durationMs > 0
                                      ? (value) {
                                          final target = Duration(
                                            milliseconds:
                                                (value * durationMs).round(),
                                          );
                                          setState(() {
                                            _seekPreviewMs = null;
                                          });
                                          ref
                                              .read(playerStateProvider.notifier)
                                              .seek(target);
                                        }
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 38,
                            child: Text(
                              _formatDuration(durationMs),
                              textAlign: TextAlign.left,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Right zone: Lyrics / Queue / EQ / Mini-mode / Volume
              Expanded(
                flex: 3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _MiniIconButton(
                      icon: isLyricsOpen
                          ? Icons.lyrics_rounded
                          : Icons.lyrics_outlined,
                      size: 19,
                      color: isLyricsOpen
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      tooltip: '歌词',
                      onPressed: _toggleLyrics,
                    ),
                    _MiniIconButton(
                      icon: Icons.queue_music_rounded,
                      size: 20,
                      color: isQueueOpen
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      tooltip: '播放队列',
                      onPressed: _openQueueSheet,
                    ),
                    if (!isCompactDesktop) ...[
                      _MiniIconButton(
                        icon: Icons.graphic_eq_rounded,
                        size: 19,
                        color: colorScheme.onSurfaceVariant,
                        tooltip: '音效与均衡器',
                        onPressed: _openEqualizer,
                      ),
                      _MiniIconButton(
                        icon: Icons.picture_in_picture_alt_rounded,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                        tooltip: '迷你窗口 / 车载模式',
                        onPressed: _openMiniOrCarMode,
                      ),
                    ],
                    const SizedBox(width: 2),
                    _MiniIconButton(
                      icon: _volumeIcon(volume),
                      size: 19,
                      color: colorScheme.onSurfaceVariant,
                      tooltip: volume <= 0.01 ? '取消静音' : '静音',
                      onPressed: () => _toggleMute(volume),
                    ),
                    SizedBox(
                      width: isCompactDesktop ? 68 : 88,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2.5,
                          activeTrackColor:
                              colorScheme.onSurface.withValues(alpha: 0.75),
                          inactiveTrackColor:
                              colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
                          thumbColor: colorScheme.onSurface,
                          overlayColor:
                              colorScheme.primary.withValues(alpha: 0.12),
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 4.5,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 10,
                          ),
                        ),
                        child: Slider(
                          value: volume,
                          onChanged: (value) {
                            if (value > 0.01) {
                              _lastNonZeroVolume = value;
                            }
                            ref
                                .read(playbackStateProvider.notifier)
                                .setVolume(value);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobilePill({
    required BuildContext context,
    required TrackModel track,
    required PlayerState playerState,
    required bool isFavorite,
    required int positionMs,
    required int durationMs,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress =
        durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      transform: Matrix4.translationValues(0, -_verticalDragOffset * 0.2, 0),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: GestureDetector(
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        onHorizontalDragUpdate: _handleHorizontalDragUpdate,
        onHorizontalDragEnd: _handleHorizontalDragEnd,
        onTap: _openFullPlayer,
        child: Container(
          height: _mobileBarHeight,
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: isDark ? 0.84 : 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.35),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.10),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: LayoutBuilder(
                builder: (context, pillConstraints) {
                  return Stack(
                    children: [
                      // Bottom progress track
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 2,
                        child: ColoredBox(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                        ),
                      ),
                      // Active progress fill sized accurately to pill width
                      Positioned(
                        bottom: 0,
                        left: 0,
                        width: pillConstraints.maxWidth * progress,
                        height: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            _buildArtwork(
                              track: track,
                              size: 44,
                              borderRadius: 10,
                              enableHoverExpand: false,
                              colorScheme: colorScheme,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    track.artistNames.isNotEmpty
                                        ? track.artistNames.join(', ')
                                        : '未知艺术家',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _MiniIconButton(
                              icon: isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20,
                              color: isFavorite
                                  ? colorScheme.error
                                  : colorScheme.onSurfaceVariant,
                              tooltip: isFavorite ? '取消喜欢' : '喜欢',
                              onPressed: () => _toggleFavorite(track.id),
                            ),
                            const SizedBox(width: 2),
                            _PlayPauseButton(
                              isPlaying: playerState.isPlaying,
                              isLoading: playerState.isLoading,
                              size: 36,
                              onPressed: () {
                                final notifier =
                                    ref.read(playerStateProvider.notifier);
                                if (playerState.isPlaying) {
                                  notifier.pause();
                                } else {
                                  notifier.resume();
                                }
                              },
                            ),
                            _MiniIconButton(
                              icon: Icons.skip_next_rounded,
                              size: 24,
                              color: colorScheme.onSurface,
                              tooltip: '下一首',
                              onPressed: () =>
                                  ref.read(playerStateProvider.notifier).next(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArtwork({
    required TrackModel track,
    required double size,
    required double borderRadius,
    required bool enableHoverExpand,
    required ColorScheme colorScheme,
  }) {
    final imageUrl = track.imageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    Widget art = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (_, __) => _VinylFallbackArt(
                size: size,
                colorScheme: colorScheme,
              ),
              errorWidget: (_, __, ___) => _VinylFallbackArt(
                size: size,
                colorScheme: colorScheme,
              ),
            )
          : _VinylFallbackArt(size: size, colorScheme: colorScheme),
    );

    if (enableHoverExpand) {
      art = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _artworkHovered = true),
        onExit: (_) => setState(() => _artworkHovered = false),
        child: GestureDetector(
          onTap: _openFullPlayer,
          child: AnimatedScale(
            scale: _artworkHovered ? 1.04 : 1.0,
            duration: const Duration(milliseconds: 160),
            child: Stack(
              alignment: Alignment.center,
              children: [
                art,
                AnimatedOpacity(
                  opacity: _artworkHovered ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Hero(
      tag: 'player_art',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: art,
      ),
    );
  }
}

class _VinylFallbackArt extends StatelessWidget {
  final double size;
  final ColorScheme colorScheme;

  const _VinylFallbackArt({
    required this.size,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Color(0xFF343440),
            Color(0xFF1D1D24),
            Color(0xFF111115),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
          ),
          Icon(
            Icons.music_note_rounded,
            size: size * 0.44,
            color: colorScheme.primary.withValues(alpha: 0.85),
          ),
        ],
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final bool isLoading;
  final double size;
  final VoidCallback onPressed;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.isLoading,
    required this.size,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: isPlaying ? '暂停' : '播放',
      child: Material(
        color: colorScheme.primary,
        elevation: 2,
        shadowColor: colorScheme.primary.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: size * 0.44,
                      height: size * 0.44,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: size * 0.62,
                      color: colorScheme.onPrimary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final String tooltip;
  final VoidCallback onPressed;

  const _MiniIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        tooltip: tooltip,
        icon: Icon(icon, size: size, color: color),
        onPressed: onPressed,
      ),
    );
  }
}
