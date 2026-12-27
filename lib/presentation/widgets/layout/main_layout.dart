import 'package:audio_player_ui/audio_player_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/config/route_tokens.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/presentation/widgets/player/mini_player.dart';
import 'package:pyro_music/presentation/widgets/player/side_queue_lyrics_drawer.dart';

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
    final drawerMode = ref.watch(sideDrawerModeProvider);
    final hasTrack = playerState.currentTrack != null;
    final currentPath = GoRouterState.of(context).uri.path;
    final selectedIndex = _selectedIndexForPath(currentPath);
    final colorScheme = Theme.of(context).colorScheme;
    final isDesktopDrawerEnabled =
        MediaQuery.sizeOf(context).width >= kSideDrawerDesktopBreakpoint;
    final showSideDrawer =
        isDesktopDrawerEnabled && drawerMode != SideDrawerMode.closed;

    return AdaptivePlayerShell(
      railLeading: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 16),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primary,
                Color.lerp(colorScheme.primary, colorScheme.tertiary, 0.45)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.26),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.graphic_eq_rounded,
            color: colorScheme.onPrimary,
            size: 22,
          ),
        ),
      ),
      destinations: [
        AdaptiveShellDestination(
          label: AppLocalizations.of(context).nav_home,
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
        AdaptiveShellDestination(
          label: AppLocalizations.of(context).nav_library,
          icon: Icons.library_music_outlined,
          selectedIcon: Icons.library_music_rounded,
        ),
        AdaptiveShellDestination(
          label: AppLocalizations.of(context).nav_search,
          icon: Icons.search_outlined,
          selectedIcon: Icons.search_rounded,
        ),
        AdaptiveShellDestination(
          label: AppLocalizations.of(context).nav_plugins,
          icon: Icons.extension_outlined,
          selectedIcon: Icons.extension_rounded,
        ),
        AdaptiveShellDestination(
          label: AppLocalizations.of(context).nav_settings,
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings_rounded,
        ),
      ],
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index >= 0 && index < _routePaths.length) {
          debugPrint('[MainLayout] Navigating to ${_routePaths[index]}');
          context.go(_routePaths[index]);
        }
      },
      body: Row(
        children: [
          Expanded(child: child),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerRight,
            child: showSideDrawer
                ? const SideQueueLyricsDrawer()
                : const SizedBox.shrink(),
          ),
        ],
      ),
      miniPlayer: const MiniPlayer(),
      showMiniPlayer: hasTrack,
      onMiniPlayerTap: () => context.push(RouteTokens.player),
    );
  }
}
