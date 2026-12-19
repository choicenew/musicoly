import 'package:lyric_protocol/lyric_protocol.dart';

import 'lrc_parser_driver.dart';

enum LyricFormat {
  lrc,
  vtt,
  ttml,
  yrc,
  qrc,
  krc,
}

/// Pure multi-format word-by-word lyric parser supporting LRC, VTT, TTML (AMLL),
/// YRC, QRC, and KRC without any third-party platform network coupling.
class MultiFormatLyricParser {
  final LrcParserDriver _lrcParser = LrcParserDriver();

  LyricFormat detectFormat(String content) {
    final trimmed = content.trimLeft();
    if (trimmed.startsWith('WEBVTT')) return LyricFormat.vtt;
    if (trimmed.startsWith('<tt') || trimmed.contains('<tt ')) {
      return LyricFormat.ttml;
    }
    if (RegExp(r'\[\d+,\d+\]\(\d+,\d+,\d+\)').hasMatch(trimmed)) {
      return LyricFormat.yrc;
    }
    if (RegExp(r'\[\d+,\d+\]<\d+,\d+,\d+>').hasMatch(trimmed)) {
      return LyricFormat.krc;
    }
    if (RegExp(r'\[\d+,\d+\].*\(\d+,\d+\)').hasMatch(trimmed)) {
      return LyricFormat.qrc;
    }
    return LyricFormat.lrc;
  }

  List<LyricLineEntity> parse(String content, {LyricFormat? format}) {
    final detected = format ?? detectFormat(content);
    switch (detected) {
      case LyricFormat.vtt:
        return parseVtt(content);
      case LyricFormat.ttml:
        return parseTtml(content);
      case LyricFormat.yrc:
        return parseYrc(content);
      case LyricFormat.qrc:
        return parseQrc(content);
      case LyricFormat.krc:
        return parseKrc(content);
      case LyricFormat.lrc:
        return _lrcParser.parseRawLrc(content);
    }
  }

  List<LyricLineEntity> parseVtt(String content) {
    final result = <LyricLineEntity>[];
    final blocks = content.replaceAll('\r\n', '\n').split(RegExp(r'\n{2,}'));
    final timeReg = RegExp(
      r'(?:(\d{2}):)?(\d{2}):(\d{2})\.(\d{3})\s*-->\s*(?:(\d{2}):)?(\d{2}):(\d{2})\.(\d{3})',
    );

    for (final block in blocks) {
      final lines = block.trim().split('\n');
      for (var i = 0; i < lines.length; i++) {
        final match = timeReg.firstMatch(lines[i]);
        if (match != null) {
          final start = Duration(
            hours: int.parse(match.group(1) ?? '0'),
            minutes: int.parse(match.group(2)!),
            seconds: int.parse(match.group(3)!),
            milliseconds: int.parse(match.group(4)!),
          );
          final text = lines
              .sublist(i + 1)
              .join(' ')
              .replaceAll(RegExp(r'<[^>]+>'), '')
              .trim();
          if (text.isNotEmpty) {
            result.add(LyricLineEntity(startTime: start, text: text));
          }
          break;
        }
      }
    }
    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  List<LyricLineEntity> parseTtml(String content) {
    final result = <LyricLineEntity>[];
    final pReg = RegExp(
      r'<p\b[^>]*begin="([^"]+)"[^>]*>(.*?)</p>',
      dotAll: true,
    );
    final spanReg = RegExp(
      r'<span\b[^>]*begin="([^"]+)"[^>]*end="([^"]+)"[^>]*>(.*?)</span>',
      dotAll: true,
    );

    for (final pMatch in pReg.allMatches(content)) {
      final lineStart = _parseTtmlTime(pMatch.group(1)!);
      final inner = pMatch.group(2)!;
      final words = <SyllableWordEntity>[];

      for (final sMatch in spanReg.allMatches(inner)) {
        final wStart = _parseTtmlTime(sMatch.group(1)!);
        final wEnd = _parseTtmlTime(sMatch.group(2)!);
        final wordText = sMatch.group(3)!.replaceAll(RegExp(r'<[^>]+>'), '');
        if (wordText.isNotEmpty) {
          words.add(SyllableWordEntity(
            word: wordText,
            startTime: wStart,
            duration: wEnd > wStart ? wEnd - wStart : Duration.zero,
          ));
        }
      }

      final plainText = words.isNotEmpty
          ? words.map((w) => w.word).join()
          : inner.replaceAll(RegExp(r'<[^>]+>'), '').trim();

      if (plainText.isNotEmpty) {
        result.add(LyricLineEntity(
          startTime: lineStart,
          text: plainText,
          words: words,
        ));
      }
    }
    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  List<LyricLineEntity> parseYrc(String content) {
    final result = <LyricLineEntity>[];
    final lineReg = RegExp(r'^\[(\d+),(\d+)\](.*)$');
    final wordReg = RegExp(r'\((\d+),(\d+),\d+\)([^\(]*)');

    for (final rawLine in content.split('\n')) {
      final lineMatch = lineReg.firstMatch(rawLine.trim());
      if (lineMatch == null) continue;
      final lineStart = Duration(milliseconds: int.parse(lineMatch.group(1)!));
      final body = lineMatch.group(3)!;
      final words = <SyllableWordEntity>[];

      for (final wMatch in wordReg.allMatches(body)) {
        final wStart = Duration(milliseconds: int.parse(wMatch.group(1)!));
        final wDur = Duration(milliseconds: int.parse(wMatch.group(2)!));
        final wText = wMatch.group(3)!;
        if (wText.isNotEmpty) {
          words.add(SyllableWordEntity(
            word: wText,
            startTime: wStart,
            duration: wDur,
          ));
        }
      }

      final text = words.map((w) => w.word).join();
      if (text.isNotEmpty) {
        result.add(LyricLineEntity(
          startTime: lineStart,
          text: text,
          words: words,
        ));
      }
    }
    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  List<LyricLineEntity> parseQrc(String content) {
    final result = <LyricLineEntity>[];
    final lineReg = RegExp(r'^\[(\d+),(\d+)\](.*)$');
    final wordReg = RegExp(r'([^\(\)]+?)\((\d+),(\d+)\)');

    for (final rawLine in content.split('\n')) {
      final lineMatch = lineReg.firstMatch(rawLine.trim());
      if (lineMatch == null) continue;
      final lineStart = Duration(milliseconds: int.parse(lineMatch.group(1)!));
      final body = lineMatch.group(3)!;
      final words = <SyllableWordEntity>[];

      for (final wMatch in wordReg.allMatches(body)) {
        final wText = wMatch.group(1)!;
        final wStart = Duration(milliseconds: int.parse(wMatch.group(2)!));
        final wDur = Duration(milliseconds: int.parse(wMatch.group(3)!));
        if (wText.isNotEmpty) {
          words.add(SyllableWordEntity(
            word: wText,
            startTime: wStart,
            duration: wDur,
          ));
        }
      }

      final text = words.map((w) => w.word).join();
      if (text.isNotEmpty) {
        result.add(LyricLineEntity(
          startTime: lineStart,
          text: text,
          words: words,
        ));
      }
    }
    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  List<LyricLineEntity> parseKrc(String content) {
    final result = <LyricLineEntity>[];
    final lineReg = RegExp(r'^\[(\d+),(\d+)\](.*)$');
    final wordReg = RegExp(r'<(\d+),(\d+),\d+>([^<]*)');

    for (final rawLine in content.split('\n')) {
      final lineMatch = lineReg.firstMatch(rawLine.trim());
      if (lineMatch == null) continue;
      final lineStartMs = int.parse(lineMatch.group(1)!);
      final lineStart = Duration(milliseconds: lineStartMs);
      final body = lineMatch.group(3)!;
      final words = <SyllableWordEntity>[];

      for (final wMatch in wordReg.allMatches(body)) {
        final offsetMs = int.parse(wMatch.group(1)!);
        final durMs = int.parse(wMatch.group(2)!);
        final wText = wMatch.group(3)!;
        if (wText.isNotEmpty) {
          words.add(SyllableWordEntity(
            word: wText,
            startTime: Duration(milliseconds: lineStartMs + offsetMs),
            duration: Duration(milliseconds: durMs),
          ));
        }
      }

      final text = words.map((w) => w.word).join();
      if (text.isNotEmpty) {
        result.add(LyricLineEntity(
          startTime: lineStart,
          text: text,
          words: words,
        ));
      }
    }
    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  Duration _parseTtmlTime(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('s')) {
      final secs = double.tryParse(trimmed.substring(0, trimmed.length - 1)) ?? 0;
      return Duration(milliseconds: (secs * 1000).round());
    }
    final parts = trimmed.split(':');
    if (parts.length == 3) {
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final secParts = parts[2].split('.');
      final s = int.parse(secParts[0]);
      final ms = secParts.length > 1
          ? int.parse(secParts[1].padRight(3, '0').substring(0, 3))
          : 0;
      return Duration(hours: h, minutes: m, seconds: s, milliseconds: ms);
    }
    if (parts.length == 2) {
      final m = int.parse(parts[0]);
      final secParts = parts[1].split('.');
      final s = int.parse(secParts[0]);
      final ms = secParts.length > 1
          ? int.parse(secParts[1].padRight(3, '0').substring(0, 3))
          : 0;
      return Duration(minutes: m, seconds: s, milliseconds: ms);
    }
    return Duration.zero;
  }
}
