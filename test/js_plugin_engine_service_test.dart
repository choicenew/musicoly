import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('JsPluginEngineService loads Spotube, LX Music, MusicFree, and Scrobbler JS plugins in real QuickJS', () async {
    final engine = JsPluginEngineService();
    addTearDown(engine.dispose);

    // 1. Spotube JS plugin
    final spotube = await engine.loadScript(
      id: 'test_spotube',
      script: '''
globalThis.SpotubePlugin = {
  manifest: function() {
    return { name: 'Demo Spotube Source', version: '1.2.3', author: 'Test', capabilities: ['search', 'stream'] };
  },
  search: function(query, page) {
    return [{ id: 'sp_1', title: 'Track for ' + query, page: page }];
  },
  getStreamUrl: function(track) {
    return { url: 'https://example.com/' + track.id + '.m4a' };
  }
};
''',
    );
    expect(spotube.ecosystem, JsPluginEcosystem.spotube);
    expect(spotube.name, 'Demo Spotube Source');
    final spResults = await engine.search('test_spotube', 'ambient', page: 2) as List;
    expect(spResults.first['id'], 'sp_1');
    expect(spResults.first['page'], 2);
    final spStream = await engine.getStreamUrl('test_spotube', {'id': 'sp_1'}) as Map;
    expect(spStream['url'], 'https://example.com/sp_1.m4a');

    // 2. LX Music (洛雪) JS plugin
    final lx = await engine.loadScript(
      id: 'test_lx',
      fallbackName: 'lx_demo',
      script: '''
globalThis.lx.on(globalThis.lx.EVENT_NAMES.request, function(data) {
  return 'lx_ok_' + globalThis.lx.utils.crypto.md5('abc');
});
''',
    );
    expect(lx.ecosystem, JsPluginEcosystem.lxMusic);

    // 3. MusicFree CommonJS plugin
    final mf = await engine.loadScript(
      id: 'test_mf',
      script: '''
var axios = require('axios');
module.exports = {
  platform: 'DemoMusicFree',
  version: '2.0.0',
  search: function(query, page) {
    return [{ id: 'mf_1', title: query, hasAxios: typeof axios.get === 'function' }];
  }
};
''',
    );
    expect(mf.ecosystem, JsPluginEcosystem.musicFree);
    expect(mf.name, 'DemoMusicFree');
    final mfResults = await engine.search('test_mf', 'jazz') as List;
    expect(mfResults.first['hasAxios'], isTrue);

    // 4. Scrobbler JS plugin hook dispatch
    await engine.loadScript(
      id: 'test_scrobbler',
      script: '''
var _last = null;
globalThis.onScrobble = function(track) { _last = track.title; return { ok: true, title: _last }; };
''',
    );
    await engine.dispatchScrobbleHook('onScrobble', {'title': 'Night Drive'});

    expect(engine.plugins.length, 4);
  });
}
