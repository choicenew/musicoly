import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_spotube_driver/pyro_spotube_driver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SpotubeSourceExecutor', () {
    late SpotubeSourceExecutor executor;

    const testScript = '''
SpotubePlugin.search = async function(query, page) {
  return [
    {
      id: 'track-1',
      title: 'Lofi Beat ' + query,
      author: 'Spotube Artist',
      coverUrl: 'https://example.com/cover.jpg',
      contentUrl: 'https://example.com/track/1',
      duration: 180
    }
  ];
};

SpotubePlugin.getStreamUrl = async function(track) {
  return {
    id: track.id,
    title: 'Stream Title',
    contentUrl: 'https://cdn.example.com/stream/' + track.id + '.mp3'
  };
};
''';

    const source = PyroSource(
      id: 'spotube_test_source',
      name: 'Spotube Test',
      protocol: 'spotube',
      contentType: 'audio',
      rawDefinition: testScript,
    );

    setUp(() {
      executor = SpotubeSourceExecutor();
    });

    tearDown(() async {
      await executor.dispose();
    });

    test('verifySource returns 1 for valid script', () async {
      final status = await executor.verifySource(source);
      expect(status, 1);
    });

    test('search returns mapped MediaEntity list', () async {
      final results = await executor.search(source, 'chill', 1);
      expect(results, hasLength(1));
      final item = results.first;
      expect(item.id, 'track-1');
      expect(item.title, 'Lofi Beat chill');
      expect(item.sourceId, 'spotube_test_source');
      expect(item.contentUrl, 'https://example.com/track/1');
      expect(item.creators['author'], 'Spotube Artist');
    });

    test('getDetail resolves stream url into MediaEntity', () async {
      final detail = await executor.getDetail(source, 'track-1');
      expect(detail, isNotNull);
      expect(detail!.id, 'track-1');
      expect(detail.title, 'Stream Title');
      expect(detail.contentUrl, 'https://cdn.example.com/stream/track-1.mp3');
      expect(detail.sourceId, 'spotube_test_source');
    });
  });
}
