import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

class _YourCallRulePluginBridge extends JsBridgeModule {
  _YourCallRulePluginBridge({required this.onResult});

  final void Function(Map<String, dynamic> result) onResult;

  @override
  String get moduleId => 'yourcallrule_plugin_bridge';

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel('PluginResultChannel', (args) {
      final decoded = args is String ? jsonDecode(args) : args;
      if (decoded is Map) {
        onResult(Map<String, dynamic>.from(decoded));
      }
      return {'ok': true};
    });

    context.registerChannel('httpFetch', (args) async {
      return {'status': 200, 'body': '{}'};
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('加载并运行 yourcallrule/plugins html 下的真实 JS 插件', () async {
    final pluginPaths = [
      '/home/antigravity/choicenew/yourcallrule/plugins html/tellows_api.js',
      '/home/antigravity/choicenew/yourcallrule/plugins html/slickly CN.js',
      '/home/antigravity/choicenew/yourcallrule/plugins html/callfilter.js',
    ];

    for (final path in pluginPaths) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: '插件文件应存在: $path');

      final results = <Map<String, dynamic>>[];
      final runtime = JsRuntimeCore();
      runtime.registerModule(ConsoleJsModule());
      runtime.registerModule(_YourCallRulePluginBridge(onResult: results.add));

      await runtime.init();
      await runtime.evaluate(file.readAsStringSync());

      final probe = await runtime.evaluate('''
        (function() {
          sendMessage('PluginResultChannel', JSON.stringify({
            plugin: '${path.split('/').last}',
            status: 'loaded'
          }));
          return JSON.stringify({ ok: true });
        })();
      ''');

      final decoded = jsonDecode(probe.toString()) as Map<String, dynamic>;
      expect(decoded['ok'], isTrue);
      expect(results, isNotEmpty);
      expect(results.first['status'], 'loaded');

      await runtime.dispose();
    }
  });
}
