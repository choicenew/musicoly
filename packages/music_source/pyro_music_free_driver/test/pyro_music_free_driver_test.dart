import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_music_free_driver/pyro_music_free_driver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MusicFreeSourceExecutor', () {
    test('search invokes module.exports.search and maps results to MediaEntity', () async {
      final executor = MusicFreeSourceExecutor();
      addTearDown(executor.dispose);

      const source = PyroSource(
        id: 'mock_music_free',
        name: 'Mock MusicFree',
        protocol: 'music_free',
        contentType: 'audio',
        rawDefinition: '''
          var CryptoJS = require('crypto-js');
          module.exports = {
            platform: 'MockMusicFree',
            search: async function(query, page, type) {
              return {
                isEnd: true,
                data: [
                  {
                    id: 'track-1',
                    title: query + ' Song',
                    artist: 'Test Artist',
                    album: 'Test Album',
                    artwork: 'https://example.com/cover.jpg',
                    duration: 215,
                    hash: CryptoJS.MD5(query)
                  }
                ]
              };
            }
          };
        ''',
      );

      final results = await executor.search(source, 'hello', 1);

      expect(results, hasLength(1));
      final entity = results.first;
      expect(entity.id, 'track-1');
      expect(entity.title, 'hello Song');
      expect(entity.sourceId, 'mock_music_free');
      expect(entity.coverUrl, 'https://example.com/cover.jpg');
      expect(entity.creators['author'], 'Test Artist');
    });
  });
}
