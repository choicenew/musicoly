import 'package:flutter_test/flutter_test.dart';
import 'package:lyric_driver/lyric_driver.dart';

void main() {
  final parser = MultiFormatLyricParser();

  test('parses VTT lyrics', () {
    const vtt = '''WEBVTT

00:00:01.500 --> 00:00:04.000
Hello <b>World</b>
''';
    final lines = parser.parse(vtt);
    expect(lines.length, 1);
    expect(lines.first.startTime, const Duration(milliseconds: 1500));
    expect(lines.first.text, 'Hello World');
  });

  test('parses TTML word-by-word lyrics', () {
    const ttml = '''<tt><body><div>
<p begin="00:00:01.000" end="00:00:03.000"><span begin="00:00:01.000" end="00:00:01.500">Hel</span><span begin="00:00:01.500" end="00:00:02.000">lo</span></p>
</div></body></tt>''';
    final lines = parser.parse(ttml);
    expect(lines.length, 1);
    expect(lines.first.text, 'Hello');
    expect(lines.first.words.length, 2);
    expect(lines.first.words[1].startTime, const Duration(milliseconds: 1500));
  });

  test('parses YRC word-by-word lyrics', () {
    const yrc = '[1000,2000](1000,500,0)Hel(1500,500,0)lo';
    final lines = parser.parse(yrc);
    expect(lines.length, 1);
    expect(lines.first.text, 'Hello');
    expect(lines.first.words.length, 2);
  });

  test('parses QRC word-by-word lyrics', () {
    const qrc = '[1000,2000]Hel(1000,500)lo(1500,500)';
    final lines = parser.parse(qrc);
    expect(lines.length, 1);
    expect(lines.first.text, 'Hello');
    expect(lines.first.words.length, 2);
  });

  test('parses KRC word-by-word lyrics', () {
    const krc = '[1000,2000]<0,500,0>Hel<500,500,0>lo';
    final lines = parser.parse(krc);
    expect(lines.length, 1);
    expect(lines.first.text, 'Hello');
    expect(lines.first.words.length, 2);
    expect(lines.first.words[1].startTime, const Duration(milliseconds: 1500));
  });
}
