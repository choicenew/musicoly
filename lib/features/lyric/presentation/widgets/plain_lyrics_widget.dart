import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/features/lyric/controllers/lyric_controller.dart';

/// 纯文本歌词展示组件
class PlainLyricsWidget extends ConsumerWidget {
  final LyricData lyrics;
  final TextAlign textAlign;

  const PlainLyricsWidget({
    super.key,
    required this.lyrics,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lyricController = ref.watch(LyricController.provider);
    final theme = Theme.of(context);

    if (lyrics.plainLyrics == null || lyrics.plainLyrics!.isEmpty) {
      return Center(
        child: Text(
          '无纯文本歌词',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 16,
          ),
        ),
      );
    }

    return ValueListenableBuilder<double>(
      valueListenable: lyricController.fontSize,
      builder: (context, fontSize, _) {
        return ValueListenableBuilder<double>(
          valueListenable: lyricController.lineSpacing,
          builder: (context, lineSpacing, _) {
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
                stops: [0.0, 0.08, 0.88, 1.0],
              ).createShader(bounds),
              blendMode: BlendMode.dstIn,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32.0, 28.0, 32.0, 128.0),
                child: Align(
                  alignment: textAlign == TextAlign.left || textAlign == TextAlign.start
                      ? Alignment.centerLeft
                      : Alignment.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: SelectableText(
                      lyrics.plainLyrics!,
                      textAlign: textAlign,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: fontSize + 1,
                        height: (lineSpacing * 1.25).clamp(1.4, 3.0),
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.90),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
