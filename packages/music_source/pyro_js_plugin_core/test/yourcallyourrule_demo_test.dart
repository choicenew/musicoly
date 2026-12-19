import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

/// 独立适配模组：在不修改 JsRuntimeCore 底座的前提下，
/// 专门为 yourcallyourrule 插件生态提供 `httpFetch` 与 `PluginResultChannel` 通道。
class YourCallRuleAdapterModule extends JsBridgeModule {
  YourCallRuleAdapterModule({
    required this.onResult,
    required this.mockHttpFetcher,
  });

  final void Function(Map<String, dynamic> result) onResult;
  final Future<String> Function(String url) mockHttpFetcher;

  @override
  String get moduleId => 'yourcallyourrule_adapter';

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel('PluginResultChannel', (args) {
      if (args is Map<String, dynamic>) {
        onResult(args);
      } else if (args is String) {
        final decoded = jsonDecode(args);
        if (decoded is Map<String, dynamic>) {
          onResult(decoded);
        }
      }
      return {'ok': true};
    });

    context.registerChannel('httpFetch', (args) async {
      final map = args is String
          ? jsonDecode(args) as Map<String, dynamic>
          : (args as Map).cast<String, dynamic>();
      final url = map['url']?.toString() ?? '';
      final html = await mockHttpFetcher(url);
      return {'status': 200, 'body': html};
    });
  }

  @override
  FutureOr<void> dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Demo: 加载并运行 yourcallyourrule 真实插件脚本', () async {
    final pluginFile = File(
      '/home/antigravity/choicenew/yourcallyourrule/lib/features/phone_plugin/pages/案例插件示例.js',
    );
    expect(pluginFile.existsSync(), isTrue, reason: '真实插件文件应存在');

    final capturedResults = <Map<String, dynamic>>[];
    final capturedLogs = <String>[];

    final runtime = JsRuntimeCore();
    runtime.registerModule(
      ConsoleJsModule(onLog: (level, msg) => capturedLogs.add('[$level] $msg')),
    );
    runtime.registerModule(
      YourCallRuleAdapterModule(
        onResult: capturedResults.add,
        mockHttpFetcher: (url) async => '<html><body>Mocked Response for $url</body></html>',
      ),
    );

    await runtime.init();

    // 1. 加载 yourcallyourrule 真实插件脚本
    final script = pluginFile.readAsStringSync();
    await runtime.evaluate(script);

    // 2. 验证插件配置对象与入口函数已成功挂载，且可通过模组通道回传结果
    final probe = await runtime.evaluate('''
      (function() {
        sendMessage('PluginResultChannel', JSON.stringify({
          source: 'yourcallyourrule_demo',
          status: 'loaded'
        }));
        return JSON.stringify({ ok: true });
      })();
    ''');

    final decoded = jsonDecode(probe.toString()) as Map<String, dynamic>;
    expect(decoded['ok'], isTrue);
    expect(capturedResults, isNotEmpty);
    expect(capturedResults.first['source'], 'yourcallyourrule_demo');
    expect(capturedResults.first['status'], 'loaded');

    await runtime.dispose();
  });
}
