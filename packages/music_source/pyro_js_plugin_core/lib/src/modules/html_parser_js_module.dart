import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import '../js_bridge_module.dart';

/// Provides DOM/HTML querying (`pyroHtml.querySelector`, `querySelectorAll`,
/// `parseText`) to JS backed by `package:html`.
class HtmlParserJsModule extends JsBridgeModule {
  static const String _querySelectorChannel = '__pyro_html_query_selector__';
  static const String _querySelectorAllChannel =
      '__pyro_html_query_selector_all__';
  static const String _parseTextChannel = '__pyro_html_parse_text__';

  @override
  String get moduleId => 'html';

  /// Queries the first element matching [selector] in [html].
  ///
  /// Returns `{ text, innerHtml, outerHtml, attrs }` or `null`.
  Map<String, dynamic>? querySelector(String html, String selector) {
    final trimmedSelector = selector.trim();
    if (html.isEmpty || trimmedSelector.isEmpty) {
      return null;
    }
    try {
      final document = html_parser.parse(html);
      final element = document.querySelector(trimmedSelector);
      if (element == null) {
        return null;
      }
      return _elementToMap(element);
    } catch (e) {
      debugPrint('[HtmlParserJsModule] querySelector error: $e');
      return null;
    }
  }

  /// Queries all elements matching [selector] in [html].
  List<Map<String, dynamic>> querySelectorAll(String html, String selector) {
    final trimmedSelector = selector.trim();
    if (html.isEmpty || trimmedSelector.isEmpty) {
      return const <Map<String, dynamic>>[];
    }
    try {
      final document = html_parser.parse(html);
      return document
          .querySelectorAll(trimmedSelector)
          .map(_elementToMap)
          .toList();
    } catch (e) {
      debugPrint('[HtmlParserJsModule] querySelectorAll error: $e');
      return const <Map<String, dynamic>>[];
    }
  }

  /// Extracts plain text with HTML tags stripped from [html].
  String parseText(String html) {
    if (html.isEmpty) {
      return '';
    }
    try {
      final document = html_parser.parse(html);
      return document.body?.text ?? document.documentElement?.text ?? '';
    } catch (e) {
      debugPrint('[HtmlParserJsModule] parseText error: $e');
      return '';
    }
  }

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_querySelectorChannel, (dynamic args) {
      final map = _decodeArgs(args);
      final html = map['html']?.toString() ?? '';
      final selector = map['selector']?.toString() ?? '';
      return querySelector(html, selector);
    });

    context.registerChannel(_querySelectorAllChannel, (dynamic args) {
      final map = _decodeArgs(args);
      final html = map['html']?.toString() ?? '';
      final selector = map['selector']?.toString() ?? '';
      return querySelectorAll(html, selector);
    });

    context.registerChannel(_parseTextChannel, (dynamic args) {
      final map = _decodeArgs(args);
      final html = map['html']?.toString() ?? '';
      return parseText(html);
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  globalThis.pyroHtml = {
    querySelector: async function(html, selector) {
      var res = await sendMessage(
        '$_querySelectorChannel',
        JSON.stringify({
          html: html == null ? '' : String(html),
          selector: selector == null ? '' : String(selector)
        })
      );
      if (res == null || res === '') { return null; }
      if (typeof res === 'string') {
        try { return JSON.parse(res); } catch (_) { return null; }
      }
      return res;
    },
    querySelectorAll: async function(html, selector) {
      var res = await sendMessage(
        '$_querySelectorAllChannel',
        JSON.stringify({
          html: html == null ? '' : String(html),
          selector: selector == null ? '' : String(selector)
        })
      );
      if (res == null || res === '') { return []; }
      if (typeof res === 'string') {
        try {
          var parsed = JSON.parse(res);
          return Array.isArray(parsed) ? parsed : [];
        } catch (_) {
          return [];
        }
      }
      return Array.isArray(res) ? res : [];
    },
    parseText: async function(html) {
      var res = await sendMessage(
        '$_parseTextChannel',
        JSON.stringify({
          html: html == null ? '' : String(html)
        })
      );
      return res == null ? '' : String(res);
    }
  };
})();
''');
  }

  Map<String, dynamic> _elementToMap(dom.Element element) {
    final attrs = <String, String>{};
    element.attributes.forEach((key, value) {
      attrs[key.toString()] = value;
    });
    return <String, dynamic>{
      'text': element.text,
      'innerHtml': element.innerHtml,
      'outerHtml': element.outerHtml,
      'attrs': attrs,
    };
  }

  Map<String, dynamic> _decodeArgs(dynamic args) {
    dynamic payload = args;
    if (payload is List && payload.isNotEmpty) {
      payload = payload.first;
    }
    if (payload is String) {
      try {
        payload = jsonDecode(payload);
      } catch (_) {
        return <String, dynamic>{'html': payload};
      }
    }
    if (payload is Map) {
      return Map<String, dynamic>.from(payload);
    }
    return const <String, dynamic>{};
  }
}
