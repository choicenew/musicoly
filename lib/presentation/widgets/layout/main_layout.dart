import 'package:audio_player_ui/audio_player_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/presentation/widgets/player/mini_player.dart';

class MainLayout extends ConsumerWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  static const List<String> _routePaths = [
    RouteTokens.home,
    RouteTokens.localMusic,
    RouteTokens.search,
    RouteTokens.plugins,
    RouteTokens.settings,
  ];

  int _selectedIndexForPath(String path) {
    if (path.startsWith(RouteTokens.localMusic) ||
        path.startsWith(RouteTokens.favorites)) {
      return 1;
    }
    if (path.startsWith(RouteTokens.search)) {
      return 2;
    }
    if (path.startsWith(RouteTokens.plugins)) {
      return 3;
    }
    if (path.startsWith(RouteTokens.settings) ||
        path.startsWith(RouteTokens.cacheSettings) ||
        path.startsWith(RouteTokens.backupRestore)) {
      return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerStateProvider);
    final hasTrack = playerState.currentTrack != null;
    final currentPath = GoRouterState.of(context).uri.path;
    final selectedIndex = _selectedIndexForPath(currentPath);

    return AdaptivePlayerShell(
      destinations: const [
        AdaptiveShellDestination(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
        ),
        AdaptiveShellDestination(
          label: 'Library',
          icon: Icons.library_music_outlined,
          selectedIcon: Icons.library_music,
        ),
        AdaptiveShellDestination(
          label: 'Search',
          icon: Icons.search_outlined,
          selectedIcon: Icons.search,
        ),
        AdaptiveShellDestination(
          label: 'Plugins',
          icon: Icons.extension_outlined,
          selectedIcon: Icons.extension,
        ),
        AdaptiveShellDestination(
          label: 'Settings',
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings,
        ),
      ],
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index >= 0 && index < _routePaths.length) {
          context.go(_routePaths[index]);
        }
      },
      body: child,
      miniPlayer: const MiniPlayer(),
      showMiniPlayer: hasTrack,
      onMiniPlayerTap: () => context.push(RouteTokens.player),
    );
  }
}
