import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_js_plugin_core/pyro_js_plugin_core.dart';

class _FakeJsModuleContext implements JsModuleContext {
  final Map<String, JsChannelHandler> channels = <String, JsChannelHandler>{};
  final List<String> injectedScripts = <String>[];

  @override
  void registerChannel(String channel, JsChannelHandler handler) {
    channels[channel] = handler;
  }

  @override
  void injectScript(String js) {
    injectedScripts.add(js);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CryptoJsModule', () {
    test('computes md5, sha256, hmacSha256, base64Encode and base64Decode', () {
      final module = CryptoJsModule();
      expect(module.md5('hello'), '5d41402abc4b2a76b9719d911017c592');
      expect(
        module.sha256('hello'),
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
      // RFC 4231 / standard HMAC-SHA256 vector: key="key", data="The quick brown fox jumps over the lazy dog"
      expect(
        module.hmacSha256(
          'key',
          'The quick brown fox jumps over the lazy dog',
        ),
        'f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8',
      );
      final encoded = module.base64Encode('pyro_js');
      expect(encoded, 'cHlyb19qcw==');
      expect(module.base64Decode(encoded), 'pyro_js');
    });

    test('registers channels and executes pyroCrypto.hmacSha256 in QuickJS', () async {
      final module = CryptoJsModule();
      final context = _FakeJsModuleContext();
      await module.install(context);

      expect(context.channels.keys, containsAll(<String>[
        '__pyro_crypto_md5__',
        '__pyro_crypto_sha256__',
        '__pyro_crypto_hmac_sha256__',
        '__pyro_crypto_b64_encode__',
        '__pyro_crypto_b64_decode__',
      ]));
      expect(context.injectedScripts.single, contains('hmacSha256'));

      final runtime = JsRuntimeCore()..registerModule(CryptoJsModule());
      await runtime.init();
      try {
        final evalResult = await runtime.evaluateAsync('''
          (async function() {
            var digest = await pyroCrypto.hmacSha256(
              'key',
              'The quick brown fox jumps over the lazy dog'
            );
            return JSON.stringify({ digest: digest });
          })()
        ''');
        expect(evalResult.isError, isFalse, reason: evalResult.stringResult);
        final decoded = jsonDecode(evalResult.stringResult) as Map<String, dynamic>;
        expect(
          decoded['digest'],
          'f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8',
        );
      } finally {
        await runtime.dispose();
      }
    });
  });

  group('StorageJsModule', () {
    test('supports get, set, remove and clear', () {
      final module = StorageJsModule(initialData: <String, dynamic>{'a': 1});
      expect(module.get('a'), 1);

      module.set('b', 'two');
      expect(module.get('b'), 'two');

      module.remove('a');
      expect(module.get('a'), isNull);

      module.clear();
      expect(module.get('b'), isNull);
    });

    test('registers channels and handles JS bridge calls', () async {
      final module = StorageJsModule();
      final context = _FakeJsModuleContext();
      await module.install(context);

      await context.channels['__pyro_storage_set__']!(<String, dynamic>{
        'key': 'token',
        'value': 'abc123',
      });
      expect(
        await context.channels['__pyro_storage_get__']!(<String, dynamic>{'key': 'token'}),
        'abc123',
      );

      await context.channels['__pyro_storage_remove__']!(<String, dynamic>{
        'key': 'token',
      });
      expect(
        await context.channels['__pyro_storage_get__']!(<String, dynamic>{'key': 'token'}),
        isNull,
      );
    });
  });

  group('ConsoleJsModule & NetworkJsModule', () {
    test('ConsoleJsModule forwards log levels to callback', () async {
      final logs = <String>[];
      final module = ConsoleJsModule(
        onLog: (level, message) => logs.add('$level:$message'),
      );
      final context = _FakeJsModuleContext();
      await module.install(context);

      await context.channels['__pyro_console__']!(<String, dynamic>{
        'level': 'warn',
        'message': 'careful',
      });
      expect(logs, <String>['warn:careful']);
    });

    test('NetworkJsModule delegates requests and parses JSON vs non-JSON body', () async {
      final capturedRequests = <Map<String, dynamic>>[];
      final runtime = JsRuntimeCore()
        ..registerModule(
          NetworkJsModule(
            requestHandler: (req) async {
              capturedRequests.add(req);
              final url = req['url']?.toString() ?? '';
              if (url.contains('/json')) {
                return <String, dynamic>{
                  'status': 200,
                  'body': jsonEncode(<String, dynamic>{
                    'ok': true,
                    'method': req['method'],
                    'echo': req['body'],
                  }),
                };
              }
              return <String, dynamic>{
                'status': 200,
                'body': '<html><body>plain html</body></html>',
              };
            },
          ),
        );

      await runtime.init();
      try {
        final evalResult = await runtime.evaluateAsync('''
          (async function() {
            var getRes = await pyroNet.get('https://api.example.com/json', {
              headers: { 'X-Test': '1' }
            });
            var postRes = await pyroNet.post(
              'https://api.example.com/json/submit',
              { name: 'pyro' },
              { headers: { 'Content-Type': 'application/json' } }
            );
            var htmlRes = await pyroNet.get('https://api.example.com/page');
            return JSON.stringify({
              getRes: getRes,
              postRes: postRes,
              htmlRes: htmlRes
            });
          })()
        ''');
        expect(evalResult.isError, isFalse, reason: evalResult.stringResult);
        final decoded = jsonDecode(evalResult.stringResult) as Map<String, dynamic>;

        final getRes = decoded['getRes'] as Map<String, dynamic>;
        expect(getRes['status'], 200);
        expect(getRes['body'], isA<String>());
        expect((getRes['data'] as Map)['ok'], isTrue);
        expect((getRes['data'] as Map)['method'], 'GET');

        final postRes = decoded['postRes'] as Map<String, dynamic>;
        expect((postRes['data'] as Map)['method'], 'POST');
        expect((postRes['data'] as Map)['echo'], <String, dynamic>{'name': 'pyro'});

        final htmlRes = decoded['htmlRes'] as Map<String, dynamic>;
        expect(htmlRes['body'], '<html><body>plain html</body></html>');
        expect(htmlRes['data'], isNull);

        expect(capturedRequests.length, 3);
        expect(
          (capturedRequests.first['headers'] as Map)['X-Test'],
          '1',
        );
      } finally {
        await runtime.dispose();
      }
    });
  });

  group('HtmlParserJsModule', () {
    const sampleHtml = '''
      <html>
        <body>
          <div class="card" data-id="101">
            <h2>First <span>Item</span></h2>
            <a href="/item/101" class="link">Read More</a>
          </div>
          <div class="card" data-id="102">
            <h2>Second Item</h2>
            <a href="/item/102" class="link">Open</a>
          </div>
        </body>
      </html>
    ''';

    test('supports Dart querySelector, querySelectorAll and parseText', () {
      final module = HtmlParserJsModule();

      final first = module.querySelector(sampleHtml, 'div.card a.link');
      expect(first, isNotNull);
      expect(first!['text'], 'Read More');
      expect(first['innerHtml'], 'Read More');
      expect(first['outerHtml'], contains('href="/item/101"'));
      expect((first['attrs'] as Map)['href'], '/item/101');
      expect((first['attrs'] as Map)['class'], 'link');

      expect(module.querySelector(sampleHtml, 'section.missing'), isNull);

      final all = module.querySelectorAll(sampleHtml, 'div.card');
      expect(all.length, 2);
      expect((all[0]['attrs'] as Map)['data-id'], '101');
      expect((all[1]['attrs'] as Map)['data-id'], '102');

      final plain = module.parseText('<p>Hello <b>Pyro</b> &amp; World</p>');
      expect(plain, 'Hello Pyro & World');
    });

    test('executes pyroHtml async methods inside QuickJS runtime', () async {
      final runtime = JsRuntimeCore()..registerModule(HtmlParserJsModule());
      await runtime.init();
      try {
        final evalResult = await runtime.evaluateAsync('''
          (async function() {
            var html = ${jsonEncode(sampleHtml)};
            var one = await pyroHtml.querySelector(html, 'div.card h2');
            var missing = await pyroHtml.querySelector(html, '.non-existent');
            var links = await pyroHtml.querySelectorAll(html, 'a.link');
            var text = await pyroHtml.parseText('<div>Alpha <em>Beta</em></div>');
            return JSON.stringify({
              one: one,
              missing: missing,
              links: links,
              text: text
            });
          })()
        ''');
        expect(evalResult.isError, isFalse, reason: evalResult.stringResult);
        final decoded = jsonDecode(evalResult.stringResult) as Map<String, dynamic>;

        final one = decoded['one'] as Map<String, dynamic>;
        expect(one['text'], 'First Item');
        expect(one['innerHtml'], 'First <span>Item</span>');
        expect(one['outerHtml'], '<h2>First <span>Item</span></h2>');
        expect(one['attrs'], isA<Map>());

        expect(decoded['missing'], isNull);

        final links = decoded['links'] as List;
        expect(links.length, 2);
        expect(((links[0] as Map)['attrs'] as Map)['href'], '/item/101');
        expect(((links[1] as Map)['attrs'] as Map)['href'], '/item/102');

        expect(decoded['text'], 'Alpha Beta');
      } finally {
        await runtime.dispose();
      }
    });
  });

  group('JsPluginManifest', () {
    test('supports fromJson, toJson, fromFile and verifyChecksum', () async {
      const sampleScript = 'async function search(q, p) { return []; }\n';
      final digest = JsPluginManifest.computeSha256(sampleScript);

      final jsonMap = <String, dynamic>{
        'schemaVersion': '1.0.0',
        'id': 'org.pyro.test.sample',
        'name': 'Sample Plugin',
        'version': '1.2.3',
        'protocol': 'js',
        'contentType': 'novel',
        'entry': 'source.js',
        'baseUrl': 'https://example.com',
        'defaultLanguage': 'zh',
        'countryCode': 'CN',
        'isNsfw': false,
        'riskLevel': 'safe',
        'description': 'A sample plugin manifest',
        'author': 'Pyro Team',
        'homepage': 'https://example.com/about',
        'checksumSha256': digest,
        'capabilities': <String>['search', 'chapters', 'content'],
        'extra': <String, dynamic>{'rateLimit': 5},
      };

      final manifest = JsPluginManifest.fromJson(jsonMap);
      expect(manifest.schemaVersion, '1.0.0');
      expect(manifest.id, 'org.pyro.test.sample');
      expect(manifest.name, 'Sample Plugin');
      expect(manifest.version, '1.2.3');
      expect(manifest.protocol, 'js');
      expect(manifest.contentType, 'novel');
      expect(manifest.entry, 'source.js');
      expect(manifest.baseUrl, 'https://example.com');
      expect(manifest.defaultLanguage, 'zh');
      expect(manifest.countryCode, 'CN');
      expect(manifest.isNsfw, isFalse);
      expect(manifest.riskLevel, 'safe');
      expect(manifest.description, 'A sample plugin manifest');
      expect(manifest.author, 'Pyro Team');
      expect(manifest.homepage, 'https://example.com/about');
      expect(manifest.checksumSha256, digest);
      expect(manifest.capabilities, <String>['search', 'chapters', 'content']);
      expect(manifest.extra, <String, dynamic>{'rateLimit': 5});

      expect(manifest.verifyChecksum(sampleScript), isTrue);
      expect(manifest.verifyChecksum('$sampleScript// tampered'), isFalse);

      final roundTrip = JsPluginManifest.fromJson(manifest.toJson());
      expect(roundTrip, equals(manifest));

      final tempDir = await Directory.systemTemp.createTemp('js_manifest_test_');
      try {
        final manifestFile = File('${tempDir.path}/manifest.json');
        await manifestFile.writeAsString(jsonEncode(manifest.toJson()));
        final loaded = await JsPluginManifest.fromFile(manifestFile.path);
        expect(loaded, equals(manifest));
        expect(loaded.verifyChecksum(sampleScript), isTrue);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('applies zero-trust defaults and handles missing checksum options', () {
      final manifest = JsPluginManifest.fromJson(<String, dynamic>{
        'id': 'org.pyro.minimal',
        'name': 'Minimal',
      });
      expect(manifest.isNsfw, isTrue);
      expect(manifest.riskLevel, 'unsafe');
      expect(manifest.verifyChecksum('console.log(1);'), isTrue);
      expect(
        manifest.verifyChecksum('console.log(1);', allowMissing: false),
        isFalse,
      );
      expect(
        () => JsPluginManifest.fromJson(<String, dynamic>{'name': 'No ID'}),
        throwsFormatException,
      );
    });
  });

  group('JsRuntimeCore', () {
    test('registers modules and throws when evaluating before init', () {
      final core = JsRuntimeCore()
        ..registerModule(ConsoleJsModule())
        ..registerModule(CryptoJsModule())
        ..registerModule(StorageJsModule())
        ..registerModule(HtmlParserJsModule());

      expect(
        core.registeredModuleIds,
        containsAll(<String>['console', 'crypto', 'storage', 'html']),
      );
      expect(() => core.evaluate('1 + 1'), throwsStateError);
    });
  });
}
