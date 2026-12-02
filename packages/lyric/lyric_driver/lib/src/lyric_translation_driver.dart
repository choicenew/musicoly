import 'package:lyric_protocol/lyric_protocol.dart';

/// OuterTune Inspired Lyric Translation & Romanization Driver
class LyricTranslationDriver {
  List<LyricLineEntity> alignTranslation({
    required List<LyricLineEntity> originalLines,
    required List<LyricLineEntity> translatedLines,
  }) {
    // Match timestamps and attach translation/romanization text
    return originalLines.map((original) {
      final match = translatedLines.cast<LyricLineEntity?>().firstWhere(
            (t) => t?.startTime == original.startTime,
            orElse: () => null,
          );
      return original.copyWith(
        translation: match?.text,
      );
    }).toList();
  }
}
