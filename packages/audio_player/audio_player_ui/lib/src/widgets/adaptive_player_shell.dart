import 'package:flutter/material.dart';
import 'package:audio_player_ui/src/widgets/mini_player_widget.dart';

/// A destination item for [AdaptivePlayerShell]'s navigation rail and bottom bar.
class AdaptiveShellDestination {
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final Widget? badge;

  const AdaptiveShellDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.badge,
  });
}

/// Responsive adaptive shell ported from Spotube's AppShell & AppBottombar.
///
/// Switches between a desktop/tablet layout (`NavigationRail` + `VerticalDivider`
/// + bottom-docked player bar) and a compact mobile layout (`NavigationBar`
/// with a floating/docked `MiniPlayerWidget` above it).
class AdaptivePlayerShell extends StatelessWidget {
  final List<AdaptiveShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final Widget? miniPlayer;
  final bool showMiniPlayer;
  final VoidCallback? onMiniPlayerTap;
  final Widget? railLeading;
  final Widget? railTrailing;
  final double railBreakpoint;
  final double extendedRailBreakpoint;

  const AdaptivePlayerShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.miniPlayer,
    this.showMiniPlayer = true,
    this.onMiniPlayerTap,
    this.railLeading,
    this.railTrailing,
    this.railBreakpoint = 840.0,
    this.extendedRailBreakpoint = 1160.0,
  });

  Widget _buildIcon(IconData iconData, Widget? badge) {
    final icon = Icon(iconData);
    if (badge == null) return icon;
    return Badge(
      label: badge,
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final useRail = width >= railBreakpoint;
        final extendRail = width >= extendedRailBreakpoint;
        final playerWidget =
            miniPlayer ?? MiniPlayerWidget(onTap: onMiniPlayerTap);

        if (useRail) {
          return Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      NavigationRail(
                        extended: extendRail,
                        selectedIndex: selectedIndex,
                        onDestinationSelected: (index) {
                          debugPrint(
                            '[AdaptivePlayerShell] Rail destination selected: $index',
                          );
                          onDestinationSelected(index);
                        },
                        leading: railLeading,
                        trailing: railTrailing,
                        labelType: extendRail
                            ? NavigationRailLabelType.none
                            : NavigationRailLabelType.selected,
                        destinations: destinations
                            .map(
                              (d) => NavigationRailDestination(
                                icon: _buildIcon(d.icon, d.badge),
                                selectedIcon: _buildIcon(
                                  d.selectedIcon ?? d.icon,
                                  d.badge,
                                ),
                                label: Text(d.label),
                              ),
                            )
                            .toList(),
                      ),
                      const VerticalDivider(width: 1, thickness: 1),
                      Expanded(child: body),
                    ],
                  ),
                ),
                if (showMiniPlayer)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: playerWidget,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showMiniPlayer)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: playerWidget,
                ),
              NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  debugPrint(
                    '[AdaptivePlayerShell] BottomBar destination selected: $index',
                  );
                  onDestinationSelected(index);
                },
                destinations: destinations
                    .map(
                      (d) => NavigationDestination(
                        icon: _buildIcon(d.icon, d.badge),
                        selectedIcon: _buildIcon(
                          d.selectedIcon ?? d.icon,
                          d.badge,
                        ),
                        label: d.label,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
