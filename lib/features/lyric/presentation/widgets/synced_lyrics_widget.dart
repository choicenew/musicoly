import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/features/lyric/controllers/lyric_controller.dart';
import 'package:pyro_music/features/lyric/presentation/widgets/word_by_word_lyric_widget.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';

/// Folia Major / YesPlayMusic-inspired smooth auto-scrolling synced lyrics widget
class SyncedLyricsWidget extends ConsumerStatefulWidget {
  final LyricData lyrics;
  final TextAlign textAlign;

  const SyncedLyricsWidget({
    super.key,
    required this.lyrics,
    this.textAlign = TextAlign.center,
  });

  @override
  ConsumerState<SyncedLyricsWidget> createState() => _SyncedLyricsWidgetState();
}

class _SyncedLyricsWidgetState extends ConsumerState<SyncedLyricsWidget> {
  final ScrollController _scrollController = ScrollController();
  int _previousIndex = -1;

  void _scrollToIndex(int index, double lineSpacing) {
    if (!_scrollController.hasClients || index < 0) return;

    final itemHeight = 68.0 * lineSpacing;
    final viewportHeight = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final rawOffset = (index * itemHeight) - (viewportHeight * 0.28);
    final targetOffset = rawOffset.clamp(0.0, maxScroll);

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  double _focusOpacityForDistance(int distance, bool highlightCurrent) {
    if (!highlightCurrent) return 0.88;
    if (distance == 0) return 1.0;
    if (distance == 1) return 0.56;
    if (distance == 2) return 0.38;
    return 0.26;
  }

  double _focusScaleForDistance(int distance, bool highlightCurrent) {
    if (!highlightCurrent) return 1.0;
    if (distance == 0) return 1.0;
    if (distance == 1) return 0.94;
    return 0.90;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lyricController = ref.watch(LyricController.provider);
    final currentPosition = ref.watch(playbackStateProvider).position;
    final theme = Theme.of(context);

    if (widget.lyrics.syncedLines.isEmpty) {
      return Center(
        child: Text(
          '无同步歌词数据',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 16,
          ),
        ),
      );
    }

    final currentIndex = lyricController.currentLyricIndex.value;
    final autoScroll = lyricController.autoScroll.value;
    final highlightCurrent = lyricController.highlightCurrentLine.value;
    final lineSpacing = lyricController.lineSpacing.value;

    final isLeftAligned = widget.textAlign == TextAlign.left ||
        widget.textAlign == TextAlign.start;
    final lineAlignment =
        isLeftAligned ? Alignment.centerLeft : Alignment.center;
    final crossAxis =
        isLeftAligned ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final scaleOrigin =
        isLeftAligned ? Alignment.centerLeft : Alignment.center;

    if (autoScroll && currentIndex != _previousIndex) {
      _previousIndex = currentIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(currentIndex, lineSpacing);
      });
    }

    return ValueListenableBuilder<double>(
      valueListenable: lyricController.fontSize,
      builder: (context, fontSize, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: lyricController.showTranslation,
          builder: (context, showTranslation, _) {
            return ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, 0.12, 0.84, 1.0],
              ).createShader(bounds),
              blendMode: BlendMode.dstIn,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(32, 160, 32, 220),
                itemCount: widget.lyrics.syncedLines.length,
                itemBuilder: (context, index) {
                  final lyricLine = widget.lyrics.syncedLines[index];
                  final isCurrentLine = index == currentIndex;
                  final distance = currentIndex < 0
                      ? (index == 0 ? 0 : 2)
                      : (index - currentIndex).abs();
                  final targetOpacity =
                      _focusOpacityForDistance(distance, highlightCurrent);
                  final targetScale =
                      _focusScaleForDistance(distance, highlightCurrent);

                  const activeLineColor = Colors.white;
                  final inactiveLineColor =
                      Colors.white.withValues(alpha: 0.78);

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      hoverColor: Colors.white.withValues(alpha: 0.06),
                      splashColor:
                          theme.colorScheme.primary.withValues(alpha: 0.14),
                      onTap: () {
                        debugPrint(
                          'SyncedLyricsWidget: seek to ${lyricLine.startTime.inMilliseconds}ms',
                        );
                        ref
                            .read(playbackStateProvider.notifier)
                            .seekTo(lyricLine.startTime);
                      },
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        opacity: targetOpacity,
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          scale: targetScale,
                          alignment: scaleOrigin,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 10.0 * lineSpacing,
                              horizontal: 12.0,
                            ),
                            alignment: lineAlignment,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 780),
                              child: Column(
                                crossAxisAlignment: crossAxis,
                                children: [
                                  // 罗马音 / 拼音标注
                                  if (lyricLine.romanization != null &&
                                      lyricLine.romanization!.isNotEmpty) ...[
                                    Text(
                                      lyricLine.romanization!,
                                      textAlign: widget.textAlign,
                                      style: TextStyle(
                                        fontSize: isCurrentLine
                                            ? (fontSize - 5).clamp(11.0, 20.0)
                                            : (fontSize - 7).clamp(10.0, 18.0),
                                        color: isCurrentLine
                                            ? theme.colorScheme.primary
                                                .withValues(alpha: 0.9)
                                            : Colors.white
                                                .withValues(alpha: 0.45),
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                  ],

                                  // 主歌词行 (支持逐字与普通歌词)
                                  WordByWordLyricWidget(
                                    line: lyricLine,
                                    currentPosition: currentPosition,
                                    isCurrentLine: isCurrentLine,
                                    fontSize: fontSize + 4,
                                    activeColor: activeLineColor,
                                    inactiveColor: inactiveLineColor,
                                    textAlign: widget.textAlign,
                                  ),

                                  // 翻译歌词
                                  if (showTranslation &&
                                      lyricLine.translation != null &&
                                      lyricLine.translation!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      style: TextStyle(
                                        fontSize: isCurrentLine
                                            ? fontSize
                                            : (fontSize - 2).clamp(12.0, 22.0),
                                        fontWeight: isCurrentLine
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                        color: isCurrentLine
                                            ? Colors.white
                                                .withValues(alpha: 0.85)
                                            : Colors.white
                                                .withValues(alpha: 0.55),
                                      ),
                                      child: Text(
                                        lyricLine.translation!,
                                        textAlign: widget.textAlign,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

