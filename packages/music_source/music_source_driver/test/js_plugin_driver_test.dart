import 'package:flutter_test/flutter_test.dart';
import 'package:music_source_driver/music_source_driver.dart';

void main() {
  test('JsPluginDriver executes Spotube-style and LX-style JS plugins', () async {
    final driver = JsPluginDriver(
      id: 'test_js',
      name: 'Test JS Plugin',
      version: '1.0.0',
    );
    try {
      await driver.loadScript('''
        function searchTracks(q) {
          return [{ id: '1', title: q, sourceId: 'test_js' }];
        }
        lx.on(lx.EVENT_NAMES.request, async ({ source, action, info }) => {
          return 'https://example.com/' + source + '/' + info.id + '.mp3';
        });
      ''');

      final tracks = await driver.invokeMethod('searchTracks', ['Hello']);
      expect(tracks, isA<List>());
      expect((tracks as List).first['title'], 'Hello');

      final url = await driver.invokeMethod('lxRequest', [
        {'source': 'kw', 'action': 'musicUrl', 'info': {'id': '123'}}
      ]);
      expect(url, 'https://example.com/kw/123.mp3');
    } finally {
      await driver.unload();
    }
  });
}
