import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All 5 docs/plugins scrobbler/scraper/lyrics JS plugins load in real QuickJS', () async {
    final engine = JsPluginEngineService();
    addTearDown(engine.dispose);

    final files = <String>[
      'docs/plugins/lastfm_scrobbler_plugin.js',
      'docs/plugins/listenbrainz_scrobbler_plugin.js',
      'docs/plugins/discord_rpc_plugin.js',
      'docs/plugins/musicbrainz_scraper_plugin.js',
      'docs/plugins/lrclib_lyrics_plugin.js',
    ];

    for (final path in files) {
      expect(File(path).existsSync(), isTrue, reason: 'Missing $path');
      final loaded = await engine.loadFromFile(path);
      expect(loaded.name, isNotEmpty, reason: 'Empty name for $path');
      expect(loaded.version, isNotEmpty, reason: 'Empty version for $path');
    }

    expect(engine.plugins.length, files.length);
  });
}
