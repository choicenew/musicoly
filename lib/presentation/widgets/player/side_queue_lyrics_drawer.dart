import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';
import 'package:pyro_music/core/models/lyric_data_model.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/features/lyric/providers/lyric_provider.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/features/player/providers/queue_provider.dart';

/// Desktop width breakpoint for showing the docked right-side drawer.
const double kSideDrawerDesktopBreakpoint = 1100.0;

/// Width of the frosted desktop right-side drawer.
const double kSideDrawerWidth = 340.0;

/// Display mode of the desktop right-side drawer.
enum SideDrawerMode {
  closed,
  queue,
  lyrics,
}

/// Controls the visibility and active tab of [SideQueueLyricsDrawer].
final sideDrawerModeProvider =
    NotifierProvider<SideDrawerController, SideDrawerMode>(
  SideDrawerController.new,
);

class SideDrawerController extends Notifier<SideDrawerMode> {
  @override
  SideDrawerMode build() => SideDrawerMode.closed;

  void open(SideDrawerMode mode) {
    state = mode;
  }

  void close() {
    state = SideDrawerMode.closed;
  }

  void toggle(SideDrawerMode mode) {
    state = state == mode ? SideDrawerMode.closed : mode;
  }
}

/// Sleek frosted desktop right-side drawer containing playback queue and synced lyrics.
class SideQueueLyricsDrawer extends ConsumerWidget {
  const SideQueueLyricsDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(sideDrawerModeProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activeTab = mode == SideDrawerMode.lyrics ? 1 : 0;

    return SizedBox(
      width: kSideDrawerWidth,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: isDark ? 0.80 : 0.88),
              border: Border(
                left: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              children: [
                _DrawerHeader(
                  activeTab: activeTab,
                  onSelectTab: (index) {
                    ref.read(sideDrawerModeProvider.notifier).open(
                          index == 0
                              ? SideDrawerMode.queue
                              : SideDrawerMode.lyrics,
                        );
                  },
                  onClose: () =>
                      ref.read(sideDrawerModeProvider.notifier).close(),
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.25),
                ),
                Expanded(
                  child: IndexedStack(
                    index: activeTab,
                    children: const [
                      _DrawerQueueTab(),
                      _DrawerLyricsTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  final int activeTab;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onClose;

  const _DrawerHeader({
    required this.activeTab,
    required this.onSelectTab,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentedTabButton(
                      label: '播放队列',
                      icon: Icons.queue_music_rounded,
                      selected: activeTab == 0,
                      onTap: () => onSelectTab(0),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: _SegmentedTabButton(
                      label: '实时歌词',
                      icon: Icons.lyrics_outlined,
                      selected: activeTab == 1,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            tooltip: '关闭侧边栏',
            visualDensity: VisualDensity.compact,
            color: colorScheme.onSurfaceVariant,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentedTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colorScheme.surface.withValues(alpha: 0.92)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerQueueTab extends ConsumerStatefulWidget {
  const _DrawerQueueTab();

  @override
  ConsumerState<_DrawerQueueTab> createState() => _DrawerQueueTabState();
}

class _DrawerQueueTabState extends ConsumerState<_DrawerQueueTab> {
  final Map<String, TrackEntity?> _trackCache = {};
  List<String> _loadedQueueSignature = const [];
  bool _isLoadingTracks = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ensureTracksLoaded(ref.read(queueStateProvider).queue);
    });
  }

  Future<void> _ensureTracksLoaded(List<String> queue) async {
    if (_listEquals(queue, _loadedQueueSignature)) return;
    _loadedQueueSignature = List<String>.from(queue);

    final missingIds = queue.where((id) => !_trackCache.containsKey(id)).toList();
    if (missingIds.isEmpty) return;

    if (!GetIt.instance.isRegistered<Isar>()) {
      debugPrint('[SideDrawer] Isar not registered; using track ID fallback');
      return;
    }

    setState(() => _isLoadingTracks = true);
    try {
      final isar = GetIt.instance<Isar>();
      final loaded = <String, TrackEntity?>{};
      for (final id in missingIds) {
        final entity =
            await isar.trackEntitys.filter().trackIdEqualTo(id).findFirst();
        loaded[id] = entity;
      }
      if (!mounted) return;
      setState(() {
        _trackCache.addAll(loaded);
        _isLoadingTracks = false;
      });
    } catch (e) {
      debugPrint('[SideDrawer] Failed to resolve queue tracks: $e');
      if (!mounted) return;
      setState(() => _isLoadingTracks = false);
    }
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  String _formatDuration(int ms) {
    if (ms <= 0) return '';
    final totalSeconds = ms ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final queueState = ref.watch(queueStateProvider);
    final playerState = ref.watch(playerStateProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (!_listEquals(queueState.queue, _loadedQueueSignature)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureTracksLoaded(queueState.queue);
      });
    }

    final currentTrack = playerState.currentTrack;
    final currentTrackId = playerState.currentTrackId ?? queueState.currentTrackId;
    final queue = queueState.queue;
    final currentIdx = currentTrackId != null
        ? queue.indexOf(currentTrackId)
        : queueState.currentIndex;

    final upcomingIndices = <int>[];
    for (var i = 0; i < queue.length; i++) {
      if (i != currentIdx && (currentIdx == -1 || i > currentIdx)) {
        upcomingIndices.add(i);
      }
    }
    final earlierIndices = <int>[];
    if (currentIdx > 0) {
      for (var i = 0; i < currentIdx; i++) {
        earlierIndices.add(i);
      }
    }

    return Column(
      children: [
        // Queue action toolbar
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
          child: Row(
            children: [
              Text(
                '队列 · ${queue.length} 首',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.shuffle_rounded,
                  size: 18,
                  color: playbackState.shuffleMode
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                tooltip: playbackState.shuffleMode ? '关闭随机播放' : '随机播放',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  debugPrint('[SideDrawer] Toggling shuffle mode');
                  ref.read(playbackStateProvider.notifier).toggleShuffle();
                },
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
                onPressed: queue.isEmpty
                    ? null
                    : () {
                        debugPrint('[SideDrawer] Clearing queue');
                        ref.read(queueStateProvider.notifier).clearQueue();
                      },
                icon: const Icon(Icons.delete_sweep_outlined, size: 16),
                label: const Text('清空', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),

        // Current track highlight card
        if (currentTrack != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
            child: _CurrentTrackCard(
              track: currentTrack,
              isPlaying: playerState.isPlaying,
              onTap: () => context.push(RouteTokens.player),
            ),
          ),

        // Queue list
        Expanded(
          child: queue.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.queue_music_outlined,
                        size: 36,
                        color:
                            colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '播放队列为空',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 16),
                  children: [
                    if (upcomingIndices.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                        child: Text(
                          '接下来播放',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.78),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      ...upcomingIndices.map(
                        (idx) => _buildQueueTile(
                          context: context,
                          queue: queue,
                          index: idx,
                          isCurrent: false,
                        ),
                      ),
                    ],
                    if (earlierIndices.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                        child: Text(
                          '此前已播',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.6),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      ...earlierIndices.map(
                        (idx) => _buildQueueTile(
                          context: context,
                          queue: queue,
                          index: idx,
                          isCurrent: false,
                          dimmed: true,
                        ),
                      ),
                    ],
                    if (_isLoadingTracks && upcomingIndices.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildQueueTile({
    required BuildContext context,
    required List<String> queue,
    required int index,
    required bool isCurrent,
    bool dimmed = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final trackId = queue[index];
    final entity = _trackCache[trackId];
    final title = entity?.name ?? trackId;
    final artist = entity?.artistNames?.join(', ') ?? '';
    final duration = entity?.durationMs != null
        ? _formatDuration(entity!.durationMs)
        : '';

    return Opacity(
      opacity: dimmed ? 0.68 : 1.0,
      child: Material(
        color: isCurrent
            ? colorScheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            debugPrint('[SideDrawer] Playing queue item at index $index');
            ref.read(playbackStateProvider.notifier).playTracks(
                  queue,
                  initialIndex: index,
                );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                _MiniArtThumb(imageUrl: entity?.imageUrl, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight:
                              isCurrent ? FontWeight.w600 : FontWeight.w500,
                          color: isCurrent
                              ? colorScheme.primary
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (artist.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (duration.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    duration,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      color:
                          colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  tooltip: '从队列移除',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () {
                    debugPrint('[SideDrawer] Removing track from queue: $trackId');
                    ref.read(queueStateProvider.notifier).removeTrack(trackId);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentTrackCard extends StatelessWidget {
  final TrackModel track;
  final bool isPlaying;
  final VoidCallback onTap;

  const _CurrentTrackCard({
    required this.track,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.primaryContainer.withValues(alpha: 0.32),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.25),
              width: 0.6,
            ),
          ),
          child: Row(
            children: [
              _MiniArtThumb(imageUrl: track.imageUrl, size: 46, radius: 9),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isPlaying
                              ? Icons.equalizer_rounded
                              : Icons.pause_circle_outline_rounded,
                          size: 13,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPlaying ? '正在播放' : '已暂停',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      track.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerLyricsTab extends ConsumerStatefulWidget {
  const _DrawerLyricsTab();

  @override
  ConsumerState<_DrawerLyricsTab> createState() => _DrawerLyricsTabState();
}

class _DrawerLyricsTabState extends ConsumerState<_DrawerLyricsTab> {
  final ScrollController _scrollController = ScrollController();
  String? _lastRequestedTrackId;
  int _lastActiveIndex = -1;
  bool _userScrolling = false;
  Timer? _resumeAutoScrollTimer;

  @override
  void dispose() {
    _resumeAutoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _ensureLyricsLoaded(TrackModel? track, LyricState lyricState) {
    if (track == null) return;
    if (lyricState.currentLyrics?.trackId == track.id) {
      _lastRequestedTrackId = track.id;
      return;
    }
    if (_lastRequestedTrackId == track.id) return;
    _lastRequestedTrackId = track.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      debugPrint('[SideDrawer] Loading lyrics for track: ${track.id}');
      ref.read(lyricProvider.notifier).loadLyrics(track);
    });
  }

  int _findActiveIndex(List<LyricLine> lines, Duration position) {
    var active = -1;
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].startTime <= position) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }

  void _scrollToActiveLine(int index) {
    if (_userScrolling || !_scrollController.hasClients || index < 0) return;
    const estimatedLineHeight = 52.0;
    final viewportHeight = _scrollController.position.viewportDimension;
    final targetOffset =
        (index * estimatedLineHeight - viewportHeight * 0.32).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerStateProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final lyricState = ref.watch(lyricProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final track = playerState.currentTrack;
    _ensureLyricsLoaded(track, lyricState);

    final position = playbackState.position.inMilliseconds > 0
        ? playbackState.position
        : Duration(milliseconds: playerState.position);

    final lyrics = lyricState.currentLyrics;
    final syncedLines = lyrics?.syncedLines ?? const <LyricLine>[];
    final activeIndex =
        syncedLines.isNotEmpty ? _findActiveIndex(syncedLines, position) : -1;

    if (activeIndex != _lastActiveIndex && syncedLines.isNotEmpty) {
      _lastActiveIndex = activeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToActiveLine(activeIndex);
      });
    }

    return Column(
      children: [
        // Top mini bar with track info + full lyrics shortcut
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  track?.name ?? '暂无播放曲目',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                onPressed: () {
                  debugPrint('[SideDrawer] Opening full lyrics page');
                  context.push(RouteTokens.lyrics);
                },
                icon: const Icon(Icons.open_in_full_rounded, size: 14),
                label: const Text('全屏', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),

        Expanded(
          child: _buildLyricsContent(
            context: context,
            track: track,
            lyricState: lyricState,
            lyrics: lyrics,
            syncedLines: syncedLines,
            activeIndex: activeIndex,
          ),
        ),
      ],
    );
  }

  Widget _buildLyricsContent({
    required BuildContext context,
    required TrackModel? track,
    required LyricState lyricState,
    required LyricData? lyrics,
    required List<LyricLine> syncedLines,
    required int activeIndex,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (track == null) {
      return Center(
        child: Text(
          '播放音乐以查看实时歌词',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    if (lyricState.isLoading) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (syncedLines.isNotEmpty) {
      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification &&
              notification.dragDetails != null) {
            _userScrolling = true;
            _resumeAutoScrollTimer?.cancel();
          } else if (notification is ScrollEndNotification && _userScrolling) {
            _resumeAutoScrollTimer?.cancel();
            _resumeAutoScrollTimer = Timer(const Duration(seconds: 3), () {
              if (mounted) _userScrolling = false;
            });
          }
          return false;
        },
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          itemCount: syncedLines.length,
          itemBuilder: (context, index) {
            final line = syncedLines[index];
            final isActive = index == activeIndex;
            final distance =
                activeIndex >= 0 ? (index - activeIndex).abs() : 0;
            final opacity = isActive
                ? 1.0
                : distance <= 2
                    ? 0.65
                    : 0.42;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  debugPrint(
                    '[SideDrawer] Seeking to lyric line $index (${line.startTime})',
                  );
                  ref
                      .read(playerStateProvider.notifier)
                      .seek(line.startTime);
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: opacity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: (theme.textTheme.bodyMedium ??
                                  const TextStyle())
                              .copyWith(
                            fontSize: isActive ? 16 : 13.5,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w400,
                            color: isActive
                                ? colorScheme.primary
                                : colorScheme.onSurface,
                            height: 1.4,
                          ),
                          child: Text(
                            line.text.isNotEmpty ? line.text : '♪',
                          ),
                        ),
                        if (line.translation != null &&
                            line.translation!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            line.translation!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: isActive ? 12.5 : 11.5,
                              color: colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    final plain = lyrics?.plainLyrics;
    if (plain != null && plain.trim().isNotEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
        child: Text(
          plain,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.8,
            color: colorScheme.onSurface.withValues(alpha: 0.82),
          ),
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lyrics_outlined,
            size: 36,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 8),
          Text(
            '暂无歌词',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniArtThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final double radius;

  const _MiniArtThumb({
    required this.imageUrl,
    this.size = 40,
    this.radius = 7,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (_, __) => _placeholder(colorScheme),
              errorWidget: (_, __, ___) => _placeholder(colorScheme),
            )
          : _placeholder(colorScheme),
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return Container(
      width: size,
      height: size,
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.music_note_rounded,
        size: size * 0.45,
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
    );
  }
}
