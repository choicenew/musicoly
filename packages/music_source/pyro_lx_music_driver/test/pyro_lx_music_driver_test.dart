import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_lx_music_driver/pyro_lx_music_driver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LxMusicSourceExecutor', () {
    late LxMusicSourceExecutor executor;

    setUp(() {
      executor = LxMusicSourceExecutor();
    });

    tearDown(() async {
      await executor.dispose();
    });

    test('implements SourceExecutor and injects globalThis.lx', () async {
      expect(executor, isA<SourceExecutor>());

      const source = PyroSource(
        id: 'lx_test_source',
        name: 'LX Test Source',
        contentType: 'audio',
        protocol: 'lx_music',
        rawDefinition: '''
          lx.on(lx.EVENT_NAMES.request, async function(params) {
            return {
              url: 'https://example.com/' + params.source + '/' + params.action,
              md5: await lx.utils.crypto.md5('hello'),
              hex: lx.utils.buffer.toString(lx.utils.buffer.from('ab'), 'hex')
            };
          });

          function search(query, page, options) {
            return [
              {
                id: 'song_1',
                title: query + ' #' + page,
                mediaType: 'audio',
                author: 'LX Artist'
              }
            ];
          }
        ''',
      );

      await executor.preheatSource(source);
      expect(executor.runtimeFor(source.id), isNotNull);
      expect(executor.adapterFor(source.id), isNotNull);

      final lxResult = await executor.invokeLxRequest(source, {
        'source': 'kw',
        'action': 'musicUrl',
      });
      expect(lxResult['url'], 'https://example.com/kw/musicUrl');
      expect(lxResult['md5'], '5d41402abc4b2a76b9719d911017c592');
      expect(lxResult['hex'], '6162');

      final searchResults = await executor.search(source, 'Test Song', 1);
      expect(searchResults, hasLength(1));
      expect(searchResults.first.id, 'song_1');
      expect(searchResults.first.title, 'Test Song #1');
    });
  });
}
