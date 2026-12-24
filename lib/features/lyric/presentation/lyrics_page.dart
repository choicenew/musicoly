import 'dart:ui';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visual_stage_ui/visual_stage_ui.dart';
import 'package:pyro_music/core/models/playback_state.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/features/lyric/controllers/lyric_controller.dart';
import 'package:pyro_music/features/lyric/providers/lyric_provider.dart';
import 'package:pyro_music/features/lyric/services/floating_lyrics_service.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'package:pyro_music/presentation/widgets/common/loading_indicator.dart';

import 'widgets/plain_lyrics_widget.dart';
import 'widgets/synced_lyrics_widget.dart';

/// Folia Major / YesPlayMusic-inspired ambient lyrics stage page.
class LyricsPage extends ConsumerStatefulWidget {
  const LyricsPage({super.key});

  @override
  ConsumerState<LyricsPage> createState() => _LyricsPageState();
}

class _LyricsPageState extends ConsumerState<LyricsPage> {
  TextAlign _textAlign = TextAlign.center;

  void _toggleAlignment() {
    setState(() {
      _textAlign =
          _textAlign == TextAlign.center ? TextAlign.left : TextAlign.center;
    });
    debugPrint(
      'LyricsPage: alignment switched to ${_textAlign == TextAlign.center ? 'center' : 'left'}',
    );
  }

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 359999);
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final lyricController = ref.watch(LyricController.provider);
    final lyricState = ref.watch(lyricProvider);
    final playerState = ref.watch(playerStateProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final currentTrack = playerState.currentTrack;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0E0E14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: currentTrack == null
            ? Text(
                l10n.lyrics,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currentTrack.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (currentTrack.artistNames.isNotEmpty)
                    Text(
                      currentTrack.artistNames.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_in_picture_alt_rounded),
            tooltip: '悬浮歌词',
            onPressed: () {
              debugPrint('LyricsPage: toggle floating lyrics');
              ref
                  .read(floatingLyricsServiceProvider.notifier)
                  .toggleFloatingLyrics();
            },
          ),
          IconButton(
            icon: Icon(
              lyricState.isEditMode ? Icons.edit_off_rounded : Icons.edit_rounded,
            ),
            tooltip: lyricState.isEditMode
                ? l10n.exit_edit_mode
                : l10n.enter_edit_mode,
            onPressed: lyricController.toggleEditMode,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              switch (value) {
                case 'export':
                  _exportLyrics(context, lyricController);
                  break;
                case 'import':
                  _importLyrics(context, lyricController, currentTrack);
                  break;
                case 'search':
                  _searchLyrics(context, lyricController, currentTrack);
                  break;
                case 'settings':
                  _showLyricsSettings(context, lyricController);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'search',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.search_rounded),
                  title: Text(l10n.search_lyrics),
                ),
              ),
              PopupMenuItem<String>(
                value: 'import',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.file_upload_rounded),
                  title: Text(l10n.import_lyrics),
                ),
              ),
              PopupMenuItem<String>(
                value: 'export',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.file_download_rounded),
                  title: Text(l10n.export_lyrics),
                ),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(l10n.lyrics_settings),
                ),
              ),
            ],
          ),
        ],
      ),
      body: DynamicLyricStage(
        showThemeSwitcher: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Ambient blurred album artwork overlay + dark vignette scrim
            _AmbientBackdrop(imageUrl: currentTrack?.imageUrl),

            // Main lyrics layout
            SafeArea(
              child: Column(
                children: [
                  // Quick-toggle control chips
                  _buildControlChips(lyricController, lyricState, theme),

                  // Lyric viewport or clean empty state
                  Expanded(
                    child: _buildLyricsContent(
                      context: context,
                      lyricController: lyricController,
                      lyricState: lyricState,
                      currentTrack: currentTrack,
                    ),
                  ),

                  // Crisp bottom playback control strip
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: _LyricsPlaybackStrip(
                      track: currentTrack,
                      playbackState: playbackState,
                      isPlaying: playerState.isPlaying,
                      formatDuration: _formatDuration,
                      onPlayPause: () {
                        if (currentTrack == null) return;
                        if (playerState.isPlaying) {
                          ref.read(playbackStateProvider.notifier).pause();
                        } else {
                          ref.read(playbackStateProvider.notifier).resume();
                        }
                      },
                      onPrevious: () =>
                          ref.read(playbackStateProvider.notifier).previous(),
                      onNext: () =>
                          ref.read(playbackStateProvider.notifier).next(),
                      onToggleShuffle: () => ref
                          .read(playbackStateProvider.notifier)
                          .toggleShuffle(),
                      onToggleRepeat: () => ref
                          .read(playbackStateProvider.notifier)
                          .toggleRepeatMode(),
                      onSeek: (duration) =>
                          ref.read(playbackStateProvider.notifier).seekTo(duration),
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

  Widget _buildControlChips(
    LyricController lyricController,
    LyricState lyricState,
    ThemeData theme,
  ) {
    final fontSize = lyricController.fontSize.value;
    final showTranslation = lyricController.showTranslation.value;
    final autoScroll = lyricController.autoScroll.value;
    final showSynced = lyricState.showSyncedLyrics;
    final isCentered = _textAlign == TextAlign.center;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Font size stepper pill
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniIconButton(
                  icon: Icons.text_decrease_rounded,
                  tooltip: '减小字号',
                  onTap: fontSize > 12.0
                      ? () {
                          final next = (fontSize - 2.0).clamp(12.0, 24.0);
                          debugPrint('LyricsPage: font size -> $next');
                          lyricController.setFontSize(next);
                        }
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    fontSize.round().toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                _MiniIconButton(
                  icon: Icons.text_increase_rounded,
                  tooltip: '增大字号',
                  onTap: fontSize < 24.0
                      ? () {
                          final next = (fontSize + 2.0).clamp(12.0, 24.0);
                          debugPrint('LyricsPage: font size -> $next');
                          lyricController.setFontSize(next);
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StageChip(
            icon: Icons.translate_rounded,
            label: '译',
            selected: showTranslation,
            accentColor: theme.colorScheme.primary,
            onTap: () {
              debugPrint('LyricsPage: toggle translation');
              lyricController.toggleShowTranslation();
            },
          ),
          const SizedBox(width: 8),
          _StageChip(
            icon: isCentered
                ? Icons.format_align_center_rounded
                : Icons.format_align_left_rounded,
            label: isCentered ? '居中' : '左对齐',
            selected: !isCentered,
            accentColor: theme.colorScheme.primary,
            onTap: _toggleAlignment,
          ),
          const SizedBox(width: 8),
          _StageChip(
            icon: showSynced ? Icons.sync_rounded : Icons.notes_rounded,
            label: showSynced ? '同步' : '纯文本',
            selected: showSynced,
            accentColor: theme.colorScheme.primary,
            onTap: () {
              debugPrint('LyricsPage: toggle synced mode');
              lyricController.toggleSyncedLyrics();
            },
          ),
          const SizedBox(width: 8),
          _StageChip(
            icon: Icons.vertical_align_center_rounded,
            label: '跟随',
            selected: autoScroll,
            accentColor: theme.colorScheme.primary,
            onTap: () {
              debugPrint('LyricsPage: toggle auto scroll');
              lyricController.toggleAutoScroll();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLyricsContent({
    required BuildContext context,
    required LyricController lyricController,
    required LyricState lyricState,
    required TrackModel? currentTrack,
  }) {
    if (currentTrack == null) {
      return _LyricsEmptyState(
        icon: Icons.lyrics_outlined,
        title: '暂无播放歌曲',
        subtitle: '播放任意曲目后即可查看同步歌词，也可以先搜索或导入本地 .lrc 文件',
        onSearch: () => _searchLyrics(context, lyricController, currentTrack),
        onImport: () => _importLyrics(context, lyricController, currentTrack),
      );
    }

    final lyrics = lyricState.currentLyrics;
    if (lyrics == null) {
      if (lyricState.isLoading) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LoadingIndicator(),
              SizedBox(height: 16),
              Text(
                '正在加载歌词...',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        );
      }

      return _LyricsEmptyState(
        icon: Icons.music_note_outlined,
        title: '未找到歌词',
        subtitle: '可以为《${currentTrack.name}》在线搜索歌词或手动导入 .lrc',
        onSearch: () => _searchLyrics(context, lyricController, currentTrack),
        onImport: () => _importLyrics(context, lyricController, currentTrack),
      );
    }

    if (lyricState.showSyncedLyrics && lyrics.isSynced) {
      return SyncedLyricsWidget(
        lyrics: lyrics,
        textAlign: _textAlign,
      );
    }

    return PlainLyricsWidget(
      lyrics: lyrics,
      textAlign: _textAlign,
    );
  }

  void _exportLyrics(BuildContext context, LyricController controller) {
    final lyrics = controller.currentLyrics.value;
    if (lyrics == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有可导出的歌词')),
      );
      return;
    }

    if (!lyrics.isSynced) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('只能导出同步歌词')),
      );
      return;
    }

    final lrcContent = controller.exportToLRC();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('LRC歌词'),
        content: SingleChildScrollView(
          child: SelectableText(lrcContent),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _importLyrics(
    BuildContext context,
    LyricController controller,
    TrackModel? currentTrack,
  ) {
    if (currentTrack == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先播放一首歌曲后再导入 .lrc 歌词')),
      );
      return;
    }

    final textController = TextEditingController();
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.import_lyrics),
        content: TextField(
          controller: textController,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: l10n.paste_lrc_here,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              final lrcContent = textController.text.trim();
              if (lrcContent.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.lyrics_content_cannot_be_empty)),
                );
                return;
              }

              final success =
                  await controller.importFromLRC(lrcContent, currentTrack);
              debugPrint('LyricsPage: importFromLRC success=$success');
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? l10n.lyrics_imported_successfully
                          : l10n.failed_to_import_lyrics,
                    ),
                  ),
                );
              }
            },
            child: Text(l10n.import),
          ),
        ],
      ),
    );
  }

  void _searchLyrics(
    BuildContext context,
    LyricController controller,
    TrackModel? currentTrack,
  ) {
    final l10n = AppLocalizations.of(context);
    final textController = TextEditingController(
      text: currentTrack != null
          ? '${currentTrack.name} ${currentTrack.artistNames.join(' ')}'
          : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.search_lyrics),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.input_search_keywords,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              final query = textController.text.trim();
              if (query.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.search_keywords_cannot_be_empty)),
                );
                return;
              }

              if (context.mounted) {
                Navigator.of(context).pop();
              }

              debugPrint('LyricsPage: searchLyrics query="$query"');
              final results = await controller.searchLyrics(query);
              if (!context.mounted) return;

              if (results.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.no_lyrics_found)),
                );
                return;
              }

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.search_results),
                  content: SizedBox(
                    width: double.maxFinite,
                    height: 300,
                    child: ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final lyrics = results[index];
                        return ListTile(
                          title: Text(lyrics.trackName),
                          subtitle: Text(lyrics.artistNames),
                          trailing: Icon(
                            lyrics.isSynced ? Icons.sync : Icons.sync_disabled,
                          ),
                          onTap: () async {
                            await controller.saveLyrics(lyrics);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.lyrics_applied_successfully),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ],
                ),
              );
            },
            child: Text(l10n.search),
          ),
        ],
      ),
    );
  }

  void _showLyricsSettings(BuildContext context, LyricController controller) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.lyrics_settings),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: controller.autoScroll,
                builder: (context, autoScroll, _) {
                  return SwitchListTile(
                    title: Text(l10n.auto_scroll),
                    value: autoScroll,
                    onChanged: (_) => controller.toggleAutoScroll(),
                  );
                },
              ),
              ValueListenableBuilder<bool>(
                valueListenable: controller.highlightCurrentLine,
                builder: (context, highlight, _) {
                  return SwitchListTile(
                    title: Text(l10n.highlight_current_line),
                    value: highlight,
                    onChanged: (_) => controller.toggleHighlightCurrentLine(),
                  );
                },
              ),
              ValueListenableBuilder<bool>(
                valueListenable: controller.showTranslation,
                builder: (context, showTranslation, _) {
                  return SwitchListTile(
                    title: Text(l10n.show_translation),
                    value: showTranslation,
                    onChanged: (_) => controller.toggleShowTranslation(),
                  );
                },
              ),
              ValueListenableBuilder<double>(
                valueListenable: controller.fontSize,
                builder: (context, fontSize, _) {
                  return ListTile(
                    title: Text(l10n.font_size),
                    subtitle: Slider(
                      value: fontSize,
                      min: 12.0,
                      max: 24.0,
                      divisions: 12,
                      label: fontSize.toStringAsFixed(1),
                      onChanged: controller.setFontSize,
                    ),
                  );
                },
              ),
              ValueListenableBuilder<double>(
                valueListenable: controller.lineSpacing,
                builder: (context, lineSpacing, _) {
                  return ListTile(
                    title: Text(l10n.line_spacing),
                    subtitle: Slider(
                      value: lineSpacing,
                      min: 1.0,
                      max: 3.0,
                      divisions: 10,
                      label: lineSpacing.toStringAsFixed(1),
                      onChanged: controller.setLineSpacing,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackdrop extends StatelessWidget {
  final String? imageUrl;

  const _AmbientBackdrop({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final hasArtwork = imageUrl != null && imageUrl!.isNotEmpty;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasArtwork)
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
              child: Opacity(
                opacity: 0.42,
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          // Soft dark vignette for high-contrast lyric legibility
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.15),
                radius: 1.15,
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.62),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _StageChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            color: selected
                ? accentColor.withValues(alpha: 0.26)
                : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? accentColor.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.16),
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.78),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.82),
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(
            icon,
            size: 15,
            color: onTap != null
                ? Colors.white.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}

class _LyricsEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onSearch;
  final VoidCallback onImport;

  const _LyricsEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onSearch,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 36,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onSearch,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text('搜索歌词'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onImport,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.file_upload_outlined, size: 18),
                    label: const Text('导入 .lrc'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LyricsPlaybackStrip extends StatelessWidget {
  final TrackModel? track;
  final PlaybackStateData playbackState;
  final bool isPlaying;
  final String Function(Duration) formatDuration;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToggleShuffle;
  final VoidCallback onToggleRepeat;
  final ValueChanged<Duration> onSeek;

  const _LyricsPlaybackStrip({
    required this.track,
    required this.playbackState,
    required this.isPlaying,
    required this.formatDuration,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onToggleShuffle,
    required this.onToggleRepeat,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTrack = track != null;
    final durationMs = playbackState.duration.inMilliseconds;
    final positionMs =
        playbackState.position.inMilliseconds.clamp(0, durationMs > 0 ? durationMs : 1);
    final progress = durationMs > 0 ? positionMs / durationMs : 0.0;

    final repeatIcon = switch (playbackState.repeatMode) {
      RepeatMode.one => Icons.repeat_one_rounded,
      RepeatMode.all => Icons.repeat_rounded,
      RepeatMode.off => Icons.repeat_rounded,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                  width: 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Progress slider + timestamps
                  Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          formatDuration(playbackState.position),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 11,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 2.5,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 5,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 12,
                            ),
                            activeTrackColor: Colors.white,
                            inactiveTrackColor:
                                Colors.white.withValues(alpha: 0.22),
                            thumbColor: Colors.white,
                          ),
                          child: Slider(
                            value: progress.clamp(0.0, 1.0),
                            onChanged: hasTrack && durationMs > 0
                                ? (value) {
                                    onSeek(
                                      Duration(
                                        milliseconds:
                                            (value * durationMs).round(),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          formatDuration(playbackState.duration),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 11,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Artwork + Transport controls
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final showMeta = constraints.maxWidth >= 420;
                      return Row(
                        children: [
                          if (showMeta) ...[
                            _StripArtwork(imageUrl: track?.imageUrl),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    track?.name ?? '未在播放',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    track != null &&
                                            track!.artistNames.isNotEmpty
                                        ? track!.artistNames.join(', ')
                                        : '选择一首歌曲开始聆听',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.62),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                          ] else
                            const Spacer(),
                          IconButton(
                            iconSize: 19,
                            visualDensity: VisualDensity.compact,
                            color: playbackState.shuffleMode
                                ? theme.colorScheme.primary
                                : Colors.white.withValues(alpha: 0.7),
                            onPressed: hasTrack ? onToggleShuffle : null,
                            icon: const Icon(Icons.shuffle_rounded),
                            tooltip: '随机播放',
                          ),
                          IconButton(
                            iconSize: 24,
                            visualDensity: VisualDensity.compact,
                            color: Colors.white.withValues(alpha: 0.9),
                            onPressed: hasTrack ? onPrevious : null,
                            icon: const Icon(Icons.skip_previous_rounded),
                            tooltip: '上一首',
                          ),
                          const SizedBox(width: 4),
                          Material(
                            color: hasTrack
                                ? theme.colorScheme.primary
                                : Colors.white.withValues(alpha: 0.16),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: hasTrack ? onPlayPause : null,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: hasTrack
                                      ? theme.colorScheme.onPrimary
                                      : Colors.white54,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            iconSize: 24,
                            visualDensity: VisualDensity.compact,
                            color: Colors.white.withValues(alpha: 0.9),
                            onPressed: hasTrack ? onNext : null,
                            icon: const Icon(Icons.skip_next_rounded),
                            tooltip: '下一首',
                          ),
                          IconButton(
                            iconSize: 19,
                            visualDensity: VisualDensity.compact,
                            color: playbackState.repeatMode != RepeatMode.off
                                ? theme.colorScheme.primary
                                : Colors.white.withValues(alpha: 0.7),
                            onPressed: hasTrack ? onToggleRepeat : null,
                            icon: Icon(repeatIcon),
                            tooltip: '循环模式',
                          ),
                          if (!showMeta) const Spacer(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripArtwork extends StatelessWidget {
  final String? imageUrl;

  const _StripArtwork({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const RadialGradient(
          colors: [Color(0xFF343442), Color(0xFF16161C)],
        ),
      ),
      child: Icon(
        Icons.music_note_rounded,
        size: 18,
        color: Colors.white.withValues(alpha: 0.65),
      ),
    );

    if (imageUrl == null || imageUrl!.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl!,
        width: 42,
        height: 42,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
