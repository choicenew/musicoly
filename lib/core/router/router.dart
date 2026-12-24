import 'package:audio_player_ui/audio_player_ui.dart' hide PlayerPage;
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:music_source_ui/music_source_ui.dart';
import 'package:storage_backup_ui/storage_backup_ui.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/features/album/presentation/album_page.dart';
import 'package:pyro_music/features/artist/presentation/artist_page.dart';
import 'package:pyro_music/features/favorites/presentation/favorites_page.dart';
import 'package:pyro_music/features/home/presentation/home_page.dart';
import 'package:pyro_music/features/local_music/presentation/local_music_page.dart';
import 'package:pyro_music/features/lyric/presentation/lyrics_page.dart';
import 'package:pyro_music/features/player/presentation/player_page.dart';
import 'package:pyro_music/features/playlist/presentation/playlist_page.dart';
import 'package:pyro_music/features/plugin/runtime/js_plugin_engine_service.dart';
import 'package:pyro_music/features/search/presentation/search_page.dart';
import 'package:pyro_music/features/settings/presentation/settings_page.dart';
import 'package:pyro_music/features/settings/presentation/cache_settings_page.dart';
import 'package:pyro_music/features/stats/presentation/listening_stats_page.dart';
import 'package:pyro_music/presentation/widgets/layout/main_layout.dart';

final JsPluginEngineService _jsPluginEngine = JsPluginEngineService();

PluginRuntimeType _mapEcosystemToRuntime(JsPluginEcosystem eco) {
  return switch (eco) {
    JsPluginEcosystem.spotube => PluginRuntimeType.spotube,
    JsPluginEcosystem.lxMusic => PluginRuntimeType.lxMusic,
    JsPluginEcosystem.musicFree => PluginRuntimeType.musicFree,
    JsPluginEcosystem.pyroJs => PluginRuntimeType.pyroJs,
  };
}

PluginEntry _toPluginEntry(LoadedJsPlugin p) {
  return PluginEntry(
    id: p.id,
    name: p.name,
    version: p.version,
    author: p.author,
    description: p.description ?? '运行于 flutter_js (QuickJS) 沙盒',
    sourceUrl: p.sourceUrl,
    runtime: _mapEcosystemToRuntime(p.ecosystem),
    capabilities: p.capabilities,
    enabled: p.enabled,
  );
}

final router = GoRouter(
  initialLocation: RouteTokens.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(
          path: RouteTokens.home,
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: 'search',
              builder: (context, state) => const SearchPage(),
            ),
            GoRoute(
              path: 'settings',
              builder: (context, state) => const SettingsPage(),
            ),
            GoRoute(
              path: 'cache-settings',
              builder: (context, state) => const CacheSettingsPage(),
            ),
            GoRoute(
              path: 'stats',
              builder: (context, state) => const ListeningStatsPage(),
            ),
            GoRoute(
              path: 'local-music',
              builder: (context, state) => const LocalMusicPage(),
            ),
            GoRoute(
              path: 'favorites',
              builder: (context, state) => const FavoritesPage(),
            ),
            GoRoute(
              path: 'album/:id',
              builder: (context, state) =>
                  AlbumPage(albumId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'artist/:id',
              builder: (context, state) =>
                  ArtistPage(artistId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'playlist/:id',
              builder: (context, state) =>
                  PlaylistPage(playlistId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'plugins',
              builder: (context, state) => PluginManagerPage(
                initialPlugins: _jsPluginEngine.plugins.map(_toPluginEntry).toList(),
                onImportFromFile: () async {
                  final picked = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: const ['js', 'json', 'ht'],
                  );
                  final path = picked?.files.single.path;
                  if (path == null || path.isEmpty) return null;
                  final loaded = await _jsPluginEngine.loadFromFile(path);
                  return _toPluginEntry(loaded);
                },
                onImportFromUrl: (url) async {
                  final loaded = await _jsPluginEngine.loadFromUrl(url);
                  return _toPluginEntry(loaded);
                },
                onTogglePlugin: (pluginId, enabled) async {
                  _jsPluginEngine.setEnabled(pluginId, enabled);
                },
                onRemovePlugin: (pluginId) async {
                  await _jsPluginEngine.unloadPlugin(pluginId);
                },
              ),
            ),
            GoRoute(
              path: 'backup-restore',
              builder: (context, state) => const BackupRestorePageUI(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: RouteTokens.lyrics,
      builder: (context, state) => const LyricsPage(),
    ),
    GoRoute(
      path: RouteTokens.player,
      builder: (context, state) => const PlayerPage(),
    ),
    GoRoute(
      path: RouteTokens.carMode,
      builder: (context, state) => CarModeView(
        onExit: () => context.pop(),
      ),
    ),
  ],
);


