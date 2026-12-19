/// 单条正文净化替换规则（移植自 Night-Reader `ai_replace_rule`）
class ContentReplaceRule {
  final String name;
  final String pattern;
  final String replacement;
  final bool isRegex;
  final bool isEnabled;

  const ContentReplaceRule({
    required this.name,
    required this.pattern,
    this.replacement = '',
    this.isRegex = true,
    this.isEnabled = true,
  });
}

/// 正文广告/水印/乱码净化替换引擎
class ContentReplaceRuleEngine {
  const ContentReplaceRuleEngine();

  String applyRules(String content, List<ContentReplaceRule> rules) {
    if (content.isEmpty || rules.isEmpty) return content;
    var result = content;
    for (final rule in rules) {
      if (!rule.isEnabled || rule.pattern.isEmpty) continue;
      if (rule.isRegex) {
        try {
          final reg = RegExp(rule.pattern, multiLine: true);
          result = result.replaceAll(reg, rule.replacement);
        } catch (_) {
          // Invalid regex skipped safely without breaking chapter rendering.
        }
      } else {
        result = result.replaceAll(rule.pattern, rule.replacement);
      }
    }
    return result;
  }
}
