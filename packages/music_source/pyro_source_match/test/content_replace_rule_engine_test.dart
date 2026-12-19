import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_source_match/pyro_source_match.dart';

void main() {
  test('ContentReplaceRuleEngine cleans regex ads and preserves valid text', () {
    const engine = ContentReplaceRuleEngine();
    const raw = '第一章 正文开始。\n请记住本站域名 www.example.com ！\n故事继续。';
    const rules = [
      ContentReplaceRule(
        name: 'Remove domain ad',
        pattern: r'请记住本站域名.*！\n?',
        isRegex: true,
      ),
    ];

    final cleaned = engine.applyRules(raw, rules);
    expect(cleaned, '第一章 正文开始。\n故事继续。');
  });
}
