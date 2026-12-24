import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/core/models/playlist_model.dart';
import 'package:pyro_music/core/models/track_interface.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/playlist/presentation/widgets/playlist_info.dart';
import 'package:pyro_music/features/playlist/presentation/widgets/playlist_tracks_list.dart';
import 'package:pyro_music/features/playlist/presentation/widgets/smart_playlist_editor_dialog.dart';
import 'package:pyro_music/features/playlist/providers/playlist_provider.dart';

/// 歌单详情页面
class PlaylistPage extends ConsumerStatefulWidget {
  /// 歌单ID
  final String playlistId;

  const PlaylistPage({
    super.key,
    required this.playlistId,
  });

  @override
  ConsumerState<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends ConsumerState<PlaylistPage> {
  SmartPlaylistConfig? _smartConfig;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(playlistProvider.notifier).loadPlaylist(widget.playlistId);
    });
  }

  void _playTracks(List<TrackInterface> tracks, {required bool shuffle}) {
    if (tracks.isEmpty) {
      debugPrint('PlaylistPage: no tracks available to play');
      return;
    }
    final trackIds = tracks.map((t) => t.id).toList();
    if (shuffle) {
      trackIds.shuffle(math.Random());
    }
    debugPrint(
      'PlaylistPage: playing ${trackIds.length} tracks (shuffle=$shuffle)',
    );
    ref
        .read(playbackStateProvider.notifier)
        .playTracks(trackIds, initialIndex: 0);
  }

  Future<void> _openSmartPlaylistEditor(
    PlaylistModel playlist,
    List<TrackInterface> tracks,
  ) async {
    final initial = _smartConfig ??
        SmartPlaylistConfig(
          name: playlist.name,
          description: playlist.description ?? '',
        );

    final result = await SmartPlaylistEditorDialog.show(
      context,
      initialConfig: initial,
      previewTracks: tracks,
    );

    if (result != null && mounted) {
      setState(() {
        _smartConfig = result;
      });
      debugPrint(
        'PlaylistPage: applied smart playlist rules '
        '(${result.rules.length} rules, mode=${result.matchMode.name})',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已更新智能规则：${result.name}（${result.rules.length} 条规则）',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(playlistProvider);
    final playlist = state.selectedPlaylist;
    final allTracks = state.playlistTracks ?? [];

    if (state.isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                '正在加载歌单...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.queue_music_outlined,
                  size: 56,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  '未找到该歌单',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('返回'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final playlistModel = playlist is PlaylistModel
        ? playlist
        : PlaylistModel(
            id: playlist.id,
            platform: playlist.platform,
            name: playlist.name,
            description: playlist.description,
            imageUrl: playlist.imageUrl,
            totalTracks: allTracks.length,
          );

    final activeConfig = _smartConfig;
    final displayTracks = activeConfig != null && activeConfig.rules.isNotEmpty
        ? activeConfig.filterTracks(allTracks)
        : allTracks;

    final displayName =
        activeConfig != null && activeConfig.name.trim().isNotEmpty
            ? activeConfig.name
            : playlistModel.name;
    final displayDescription =
        activeConfig != null && activeConfig.description.trim().isNotEmpty
            ? activeConfig.description
            : playlistModel.description;

    final effectivePlaylist = playlistModel.copyWith(
      name: displayName,
      description: displayDescription,
      totalTracks: displayTracks.length,
    );

    final gradientColors = _buildCoverGradient(
      colorScheme,
      '${playlistModel.id}:${playlistModel.name}',
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          final horizontalPadding = isWide ? 32.0 : 16.0;
          const contentMaxWidth = 1080.0;

          return CustomScrollView(
            slivers: [
              // Responsive Gradient Hero Header
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        gradientColors.first.withValues(alpha: 0.34),
                        colorScheme.surface,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: contentMaxWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            12,
                            horizontalPadding,
                            24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top bar
                              Row(
                                children: [
                                  IconButton.filledTonal(
                                    onPressed: () =>
                                        Navigator.of(context).maybePop(),
                                    icon: const Icon(Icons.arrow_back),
                                    tooltip: '返回',
                                  ),
                                  const Spacer(),
                                  if (activeConfig != null &&
                                      activeConfig.rules.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: InputChip(
                                        avatar: const Icon(
                                          Icons.auto_awesome,
                                          size: 16,
                                        ),
                                        label: Text(
                                          '${activeConfig.rules.length} 条智能规则',
                                        ),
                                        onPressed: () =>
                                            _openSmartPlaylistEditor(
                                          effectivePlaylist,
                                          allTracks,
                                        ),
                                        onDeleted: () {
                                          setState(() => _smartConfig = null);
                                        },
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: () => _openSmartPlaylistEditor(
                                      effectivePlaylist,
                                      allTracks,
                                    ),
                                    icon: const Icon(Icons.tune),
                                    tooltip: '智能规则编辑',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Cover + Title Info
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _buildCoverArt(
                                      effectivePlaylist,
                                      gradientColors,
                                      colorScheme,
                                      size: 180,
                                    ),
                                    const SizedBox(width: 28),
                                    Expanded(
                                      child: _buildHeaderMeta(
                                        context,
                                        effectivePlaylist,
                                        allTracks,
                                        displayTracks,
                                        activeConfig,
                                        isWide: true,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        _buildCoverArt(
                                          effectivePlaylist,
                                          gradientColors,
                                          colorScheme,
                                          size: 124,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildHeaderTitleBlock(
                                            context,
                                            effectivePlaylist,
                                            allTracks.length,
                                            displayTracks.length,
                                            activeConfig,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    _buildQuickActions(
                                      context,
                                      effectivePlaylist,
                                      allTracks,
                                      displayTracks,
                                      compact: true,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Playlist Info Card
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: contentMaxWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 8,
                      ),
                      child: Card(
                        elevation: 0,
                        color: colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: PlaylistInfo(playlist: effectivePlaylist),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Tracks section header
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: contentMaxWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        20,
                        horizontalPadding,
                        8,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '曲目列表',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${displayTracks.length}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (activeConfig != null &&
                              activeConfig.rules.isNotEmpty)
                            Text(
                              activeConfig.matchMode.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Tracks list
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: contentMaxWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? horizontalPadding - 8 : 0,
                        0,
                        isWide ? horizontalPadding - 8 : 0,
                        32,
                      ),
                      child: PlaylistTracksList(
                        playlistId: widget.playlistId,
                        tracks: displayTracks,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderMeta(
    BuildContext context,
    PlaylistModel playlist,
    List<TrackInterface> allTracks,
    List<TrackInterface> displayTracks,
    SmartPlaylistConfig? activeConfig, {
    required bool isWide,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeaderTitleBlock(
          context,
          playlist,
          allTracks.length,
          displayTracks.length,
          activeConfig,
        ),
        const SizedBox(height: 18),
        _buildQuickActions(
          context,
          playlist,
          allTracks,
          displayTracks,
          compact: !isWide,
        ),
      ],
    );
  }

  Widget _buildHeaderTitleBlock(
    BuildContext context,
    PlaylistModel playlist,
    int totalCount,
    int matchedCount,
    SmartPlaylistConfig? activeConfig,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasRules = activeConfig != null && activeConfig.rules.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: hasRules
                ? colorScheme.tertiaryContainer
                : colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            hasRules ? '智能歌单' : '歌单',
            style: theme.textTheme.labelSmall?.copyWith(
              color: hasRules
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          playlist.name,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (playlist.description != null &&
            playlist.description!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            playlist.description!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          hasRules
              ? '匹配 $matchedCount / $totalCount 首曲目'
              : '$totalCount 首曲目',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    PlaylistModel playlist,
    List<TrackInterface> allTracks,
    List<TrackInterface> displayTracks, {
    required bool compact,
  }) {
    final playButton = FilledButton.icon(
      onPressed: displayTracks.isEmpty
          ? null
          : () => _playTracks(displayTracks, shuffle: false),
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('全部播放'),
    );

    final shuffleButton = FilledButton.tonalIcon(
      onPressed: displayTracks.isEmpty
          ? null
          : () => _playTracks(displayTracks, shuffle: true),
      icon: const Icon(Icons.shuffle_rounded),
      label: const Text('随机播放'),
    );

    final smartRuleButton = OutlinedButton.icon(
      onPressed: () => _openSmartPlaylistEditor(playlist, allTracks),
      icon: const Icon(Icons.auto_awesome_outlined, size: 18),
      label: const Text('智能规则编辑'),
    );

    if (compact) {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          playButton,
          shuffleButton,
          smartRuleButton,
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        playButton,
        shuffleButton,
        smartRuleButton,
      ],
    );
  }

  Widget _buildCoverArt(
    PlaylistModel playlist,
    List<Color> gradientColors,
    ColorScheme colorScheme, {
    required double size,
  }) {
    final imageUrl = playlist.imageUrl;
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;

    return Hero(
      tag: 'playlist_art_${playlist.id}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: hasImage
              ? Image.network(
                  imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildGradientFallback(
                      gradientColors,
                      colorScheme,
                      size: size,
                    );
                  },
                )
              : _buildGradientFallback(
                  gradientColors,
                  colorScheme,
                  size: size,
                ),
        ),
      ),
    );
  }

  Widget _buildGradientFallback(
    List<Color> gradientColors,
    ColorScheme colorScheme, {
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -size * 0.18,
            right: -size * 0.12,
            child: Container(
              width: size * 0.65,
              height: size * 0.65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            bottom: -size * 0.22,
            left: -size * 0.14,
            child: Container(
              width: size * 0.58,
              height: size * 0.58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.12),
              ),
            ),
          ),
          Icon(
            Icons.library_music_rounded,
            size: size * 0.42,
            color: colorScheme.onPrimary.withValues(alpha: 0.92),
          ),
        ],
      ),
    );
  }

  List<Color> _buildCoverGradient(ColorScheme colorScheme, String seed) {
    final hash = seed.codeUnits.fold<int>(0, (acc, c) => (acc * 31 + c) & 0xFFFF);
    final palettes = <List<Color>>[
      [colorScheme.primary, colorScheme.tertiary],
      [const Color(0xFF4F46E5), const Color(0xFF06B6D4)],
      [const Color(0xFFEC4899), const Color(0xFF8B5CF6)],
      [const Color(0xFF0D9488), const Color(0xFF2563EB)],
      [const Color(0xFFF97316), const Color(0xFFE11D48)],
      [const Color(0xFF7C3AED), const Color(0xFF3B82F6)],
    ];
    return palettes[hash % palettes.length];
  }
}
