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

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final railBg = colorScheme.surfaceContainerLowest;
        final indicatorShape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        );
        final indicatorColor = colorScheme.primary.withValues(
          alpha: isDark ? 0.18 : 0.12,
        );

        if (useRail) {
          return Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      NavigationRail(
                        backgroundColor: railBg,
                        extended: extendRail,
                        minWidth: 76,
                        minExtendedWidth: 204,
                        groupAlignment: -0.9,
                        indicatorColor: indicatorColor,
                        indicatorShape: indicatorShape,
                        selectedIconTheme: IconThemeData(
                          color: colorScheme.primary,
                          size: 22,
                        ),
                        unselectedIconTheme: IconThemeData(
                          color: colorScheme.onSurfaceVariant,
                          size: 22,
                        ),
                        selectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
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
                            : NavigationRailLabelType.all,
                        destinations: destinations
                            .map(
                              (d) => NavigationRailDestination(
                                padding: const EdgeInsets.symmetric(vertical: 2),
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
                      VerticalDivider(
                        width: 1,
                        thickness: 0.5,
                        color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                      ),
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
              NavigationBarTheme(
                data: NavigationBarThemeData(
                  height: 64,
                  backgroundColor: colorScheme.surface.withValues(alpha: 0.94),
                  elevation: 0,
                  indicatorColor: indicatorColor,
                  indicatorShape: indicatorShape,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  iconTheme: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return IconThemeData(color: colorScheme.primary, size: 22);
                    }
                    return IconThemeData(color: colorScheme.onSurfaceVariant, size: 22);
                  }),
                  labelTextStyle: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      );
                    }
                    return theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    );
                  }),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.25),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: NavigationBar(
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
