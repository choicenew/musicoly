# pyro_js_plugin_core

A pure, modular JavaScript plugin runtime core for Flutter built on `flutter_js`.

## Features

- **Modular Bridge Architecture**: Implement `JsBridgeModule` and register only the capabilities your plugin runtime needs.
- **Lifecycle-Managed Runtime**: `JsRuntimeCore` wraps `JavascriptRuntime` with explicit `registerModule`, `init`, `evaluate`, `evaluateAsync`, and `dispose`.
- **Standardized Manifest Model**: `JsPluginManifest` provides an immutable, strongly-typed manifest schema (`fromJson`, `toJson`, `fromFile`, `verifyChecksum`) with SHA-256 verification and zero-trust risk defaults.
- **Built-in Pluggable Modules**:
  - `ConsoleJsModule`: Routes `console.log`, `console.warn`, and `console.error` to `debugPrint` or a custom callback.
  - `CryptoJsModule`: Exposes `pyroCrypto.md5`, `pyroCrypto.sha256`, `pyroCrypto.hmacSha256`, `pyroCrypto.base64Encode`, and `pyroCrypto.base64Decode`.
  - `HtmlParserJsModule`: Exposes `pyroHtml.querySelector`, `pyroHtml.querySelectorAll`, and `pyroHtml.parseText` backed by `package:html`.
  - `NetworkJsModule`: Exposes `pyroNet.request(options)`, `pyroNet.get(url, options)`, and `pyroNet.post(url, body, options)` backed by an injected `JsNetworkRequestHandler`, automatically populating `data` when `body` is JSON (`null` otherwise) while keeping the raw `body`.
  - `StorageJsModule`: Provides lightweight in-memory KV storage via `pyroStorage.get/set/remove`.

## Usage

```dart
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

Future<void> main() async {
  final runtime = JsRuntimeCore()
    ..registerModule(ConsoleJsModule())
    ..registerModule(CryptoJsModule())
    ..registerModule(StorageJsModule())
    ..registerModule(HtmlParserJsModule())
    ..registerModule(
      NetworkJsModule(
        requestHandler: (req) async => {'status': 200, 'body': '{"ok":true}'},
      ),
    );

  await runtime.init();
  final result = await runtime.evaluateAsync('''
    (async function() {
      var res = await pyroNet.get('https://example.com/api');
      var text = await pyroHtml.parseText('<p>Hello</p>');
      return JSON.stringify({ data: res.data, text: text });
    })()
  ''');
  await runtime.dispose();
}
```
