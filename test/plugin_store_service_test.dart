import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';
import 'package:pyro_music/features/plugin/runtime/plugin_store_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('parseStoreIndexJson parses official docs/plugins/plugins_index.json (12 JS plugins)', () {
    final raw = File('docs/plugins/plugins_index.json').readAsStringSync();
    final items = PluginStoreService.parseStoreIndexJson(
      raw,
      sourceUrl: PluginStoreService.defaultOfficialIndexUrl,
    );
    expect(items.length, 12);
    expect(items.any((e) => e.id == 'store_telegram_channel_js'), isTrue);
    expect(items.any((e) => e.id == 'store_spotube_radio_js'), isTrue);
    expect(items.any((e) => e.id == 'store_radio_browser_js'), isTrue);
    expect(items.any((e) => e.id == 'store_podcast_itunes_rss_js'), isTrue);
    expect(items.any((e) => e.id == 'store_lastfm_scrobbler'), isTrue);
    expect(items.any((e) => e.id == 'store_listenbrainz_scrobbler'), isTrue);
    expect(items.any((e) => e.id == 'store_discord_rpc'), isTrue);
    expect(items.any((e) => e.id == 'store_musicbrainz_scraper'), isTrue);
    expect(items.any((e) => e.id == 'store_lrclib_lyrics'), isTrue);
    expect(items.any((e) => e.id == 'store_music_lib_adapter'), isTrue);
    expect(items.any((e) => e.id == 'store_sodam_source_adapter'), isTrue);
    expect(items.any((e) => e.id == 'store_external_signer_template'), isTrue);
  });

  test('parseStoreIndexJson parses third-party MusicFree subscription JSON format', () {
    const mfFeed = '''
{
  "plugins": [
    { "name": "Community MusicFree Demo", "url": "https://example.com/mf_demo.js", "version": "0.2.0" },
    { "name": "Spotube Extra Source", "url": "https://example.com/spotube_extra.js", "version": "1.1.0" }
  ]
}
''';
    final items = PluginStoreService.parseStoreIndexJson(
      mfFeed,
      sourceUrl: 'https://example.com/plugins.json',
    );
    expect(items.length, 2);
    expect(items[0].runtime, 'musicFree');
    expect(items[1].runtime, 'spotube');
  });

  test('PluginStoreService persists added/removed third-party store URLs', () async {
    final service = PluginStoreService(engine: JsPluginEngineService());
    final initial = await service.getStoreUrls();
    expect(initial, contains(PluginStoreService.defaultOfficialIndexUrl));

    final added = await service.addStoreUrl('https://community.example.com/plugins_index.json');
    expect(added.length, 2);

    final removed = await service.removeStoreUrl('https://community.example.com/plugins_index.json');
    expect(removed.length, 1);
  });
}
