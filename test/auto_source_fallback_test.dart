import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_music/features/plugin/runtime/auto_source_fallback_service.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Both music-lib and sodam JS adapter plugins load cleanly in real QuickJS and expose manifest()', () async {
    final engine = JsPluginEngineService();
    addTearDown(engine.dispose);

    final adapterPaths = <String>[
      'docs/plugins/music_lib_adapter_plugin.js',
      'docs/plugins/sodam_source_adapter_plugin.js',
    ];

    for (final path in adapterPaths) {
      expect(File(path).existsSync(), isTrue, reason: 'Missing adapter file: $path');
      final loaded = await engine.loadFromFile(path);
      expect(loaded.name, isNotEmpty, reason: 'Empty manifest name for $path');
      expect(loaded.version, '1.0.0', reason: 'Unexpected version for $path');
      expect(loaded.capabilities, contains('search'));
      expect(loaded.capabilities, contains('getStreamUrl'));
      expect(loaded.capabilities, contains('getLyrics'));
    }

    final musicLibPlugin = engine.plugins.firstWhere((p) => p.name.contains('music-lib'));
    final sodamPlugin = engine.plugins.firstWhere((p) => p.name.contains('SodaM'));
    expect(musicLibPlugin.capabilities, contains('parseLink'));
    expect(sodamPlugin.id, isNotEmpty);

    // Verify SodaM instrumental shortcut (vocal === 2) executes cleanly in QuickJS without network.
    final instrumentalLyrics = await engine.getLyrics(sodamPlugin.id, <String, dynamic>{
      'id': 'inst_001',
      'title': 'Rainy Piano',
      'vocal': 2,
    }) as Map;
    expect(instrumentalLyrics['ok'], isTrue);
    expect(instrumentalLyrics['instrumental'], isTrue);
    expect(instrumentalLyrics['plain'], isNotEmpty);
  });

  test('aggregatedSearch merges and deduplicates tracks by normalized artist::title fingerprint', () async {
    final engine = JsPluginEngineService();
    addTearDown(engine.dispose);

    await engine.loadScript(
      id: 'source_a',
      script: '''
globalThis.manifest = function() {
  return { name: 'Source A', version: '1.0.0', capabilities: ['search', 'getStreamUrl'] };
};
globalThis.search = function(query, page) {
  return {
    songs: [
      { id: 'a1', name: '夜曲', artist: '周杰伦', duration: 226 },
      { id: 'a2', title: 'Midnight Echo', artist: 'Luna  Ray', album: 'Stars', durationSeconds: 201 }
    ]
  };
};
globalThis.getStreamUrl = function(track) {
  return { url: 'https://a.example.com/' + track.id + '.mp3' };
};
''',
    );

    await engine.loadScript(
      id: 'source_b',
      script: '''
globalThis.manifest = function() {
  return { name: 'Source B', version: '1.0.0', capabilities: ['search', 'getStreamUrl'] };
};
globalThis.search = function(query, page) {
  return [
    { id: 'b1', title: '夜曲', singer: '周杰伦', album: '十一月的萧邦', cover: 'https://img.example.com/nocturne.jpg' },
    { id: 'b2', title: 'midnight echo', artist: 'luna-ray', artworkUrl: 'https://img.example.com/echo.jpg' },
    { id: 'b3', title: 'Unique Song', artist: 'Solo Artist', duration: 180000 }
  ];
};
globalThis.getStreamUrl = function(track) {
  return { url: 'https://b.example.com/' + track.id + '.flac' };
};
''',
    );

    await engine.loadScript(
      id: 'source_broken',
      script: '''
globalThis.manifest = function() {
  return { name: 'Broken Source', version: '1.0.0', capabilities: ['search'] };
};
globalThis.search = function() {
  throw new Error('Upstream timeout');
};
''',
    );

    await engine.loadScript(
      id: 'source_disabled',
      script: '''
globalThis.manifest = function() {
  return { name: 'Disabled Source', version: '1.0.0', capabilities: ['search'] };
};
globalThis.search = function() {
  return [{ id: 'd1', title: 'Should Not Appear', artist: 'Ghost' }];
};
''',
    );
    engine.setEnabled('source_disabled', false);

    final fallback = AutoSourceFallbackService(engine);
    final results = await fallback.aggregatedSearch('test', page: 1);

    expect(results.length, 3);

    final nocturne = results.firstWhere((t) => t.title == '夜曲');
    expect(nocturne.pluginIds, containsAll(<String>['source_a', 'source_b']));
    expect(nocturne.sources.length, 2);
    expect(nocturne.album, '十一月的萧邦');
    expect(nocturne.durationSeconds, 226);
    expect(nocturne.artworkUrl, 'https://img.example.com/nocturne.jpg');

    final echo = results.firstWhere((t) => t.fingerprint == 'luna ray::midnight echo');
    expect(echo.pluginIds, containsAll(<String>['source_a', 'source_b']));
    expect(echo.album, 'Stars');
    expect(echo.artworkUrl, 'https://img.example.com/echo.jpg');

    final unique = results.firstWhere((t) => t.title == 'Unique Song');
    expect(unique.pluginIds, <String>['source_b']);
    expect(unique.durationSeconds, 180);
  });

  test('resolveStreamWithFallback falls back from failing/empty plugins to healthy backup plugin', () async {
    final engine = JsPluginEngineService();
    addTearDown(engine.dispose);

    await engine.loadScript(
      id: 'primary_fail',
      script: '''
globalThis.manifest = function() {
  return { name: 'Primary Failing', version: '1.0.0', capabilities: ['getStreamUrl'] };
};
globalThis.getStreamUrl = function() {
  throw new Error('HTTP 503 Service Unavailable');
};
''',
    );

    await engine.loadScript(
      id: 'secondary_empty',
      script: '''
globalThis.manifest = function() {
  return { name: 'Secondary Empty', version: '1.0.0', capabilities: ['getStreamUrl'] };
};
globalThis.getStreamUrl = function() {
  return { url: '   ', ok: false };
};
''',
    );

    await engine.loadScript(
      id: 'backup_healthy',
      script: '''
globalThis.manifest = function() {
  return { name: 'Healthy Backup', version: '1.0.0', capabilities: ['getStreamUrl'] };
};
globalThis.getStreamUrl = function(track) {
  return {
    url: 'https://backup.example.com/stream/' + track.id + '.m4a',
    format: 'm4a',
    quality: '320k',
    headers: { 'Referer': 'https://backup.example.com/' }
  };
};
''',
    );

    final fallback = AutoSourceFallbackService(engine);
    final resolved = await fallback.resolveStreamWithFallback(
      <String, dynamic>{'id': 'track_42', 'title': 'Fallback Anthem', 'artist': 'Tester'},
      preferredPluginId: 'primary_fail',
    );

    expect(resolved, isNotNull);
    expect(resolved!.pluginId, 'backup_healthy');
    expect(resolved.url, 'https://backup.example.com/stream/track_42.m4a');
    expect(resolved.format, 'm4a');
    expect(resolved.quality, '320k');
    expect(resolved.headers['Referer'], 'https://backup.example.com/');
    expect(resolved.attemptedPluginIds, <String>['primary_fail', 'secondary_empty', 'backup_healthy']);
  });
}
