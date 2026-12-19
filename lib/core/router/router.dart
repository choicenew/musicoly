import 'package:audio_player_ui/audio_player_ui.dart' hide PlayerPage;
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
import 'package:pyro_music/features/search/presentation/search_page.dart';
import 'package:pyro_music/features/settings/presentation/settings_page.dart';
import 'package:pyro_music/features/settings/presentation/cache_settings_page.dart';
import 'package:pyro_music/features/stats/presentation/listening_stats_page.dart';
import 'package:pyro_music/presentation/widgets/layout/main_layout.dart';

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
              builder: (context, state) => const PluginManagerPage(),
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


