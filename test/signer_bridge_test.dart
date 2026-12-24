import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';
import 'package:pyro_music/features/plugin/runtime/signer_js_module.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SignerJsModule reports unavailable when unconfigured (default clean app)', () async {
    final signer = SignerJsModule();
    expect(signer.isAvailable, isFalse);

    final res = await signer.signRequest({'url': 'https://api.example.com/track'});
    expect(res['ok'], isFalse);
    expect(res['code'], 'SIGNER_UNCONFIGURED');
  });

  test('SignerJsModule forwards neutral POST /sign payload and returns signed headers', () async {
    Uri? seenUri;
    Map<String, String>? seenHeaders;
    Map<String, dynamic>? seenBody;

    final signer = SignerJsModule(
      endpoint: 'https://signer.example.com/sign',
      token: 'user-secret-token',
      httpHandler: (uri, headers, body) async {
        seenUri = uri;
        seenHeaders = headers;
        seenBody = jsonDecode(body) as Map<String, dynamic>;
        return {
          'status': 200,
          'headers': {'content-type': 'application/json'},
          'body': jsonEncode({
            'ok': true,
            'headers': {'X-Sig': 'abc123'},
            'device_id': 'dev-1',
            'elapsed_ms': 4,
          }),
        };
      },
    );

    expect(signer.isAvailable, isTrue);
    final res = await signer.signRequest({
      'url': 'https://api.example.com/track?id=42',
      'method': 'POST',
      'body': '{"id":"42"}',
    });

    expect(seenUri.toString(), 'https://signer.example.com/sign');
    expect(seenHeaders?['Authorization'], 'Bearer user-secret-token');
    expect(seenBody?['method'], 'POST');
    expect(res['ok'], isTrue);
    expect((res['headers'] as Map)['X-Sig'], 'abc123');
    expect(res['device_id'], 'dev-1');
  });

  test('QuickJS plugin can access globalThis.pyroSigner via JsPluginEngineService', () async {
    final engine = JsPluginEngineService(
      signerEndpoint: 'https://signer.example.com/sign',
      signerHttpHandler: (uri, headers, body) async => {
        'status': 200,
        'headers': <String, String>{},
        'body': jsonEncode({
          'ok': true,
          'headers': {'X-Mock-Signed': 'yes'},
        }),
      },
    );
    addTearDown(engine.dispose);

    await engine.loadScript(
      id: 'signer_demo',
      script: '''
globalThis.manifest = function() {
  return { name: 'Signer Demo', version: '1.0.0' };
};
globalThis.search = async function(q) {
  var avail = await globalThis.pyroSigner.isAvailable();
  var sig = await globalThis.pyroSigner.sign({ url: 'https://api.example.com/' + q, method: 'GET' });
  return [{ avail: avail, ok: sig.ok, sig: sig.headers && sig.headers['X-Mock-Signed'] }];
};
''',
    );

    final out = await engine.search('signer_demo', 'hello') as List;
    expect(out.first['avail'], isTrue);
    expect(out.first['ok'], isTrue);
    expect(out.first['sig'], 'yes');
  });
}
