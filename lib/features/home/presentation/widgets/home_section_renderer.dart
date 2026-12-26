import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/core/models/home_section_model.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'ad_banner_section.dart';
import 'media_carousel_section.dart';
import 'media_grid_section.dart';
import 'track_list_section.dart';

/// 100% Pure Data-Driven Universal Home Section Renderer
class HomeSectionRenderer extends StatelessWidget {
  final HomeSectionModel section;

  const HomeSectionRenderer({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    switch (section.type) {
      case HomeSectionType.quickActions:
        return _buildQuickActions(context);
      case HomeSectionType.trackList:
        return TrackListSection(
          title: section.title,
          subtitle: section.subtitle,
          items: section.items,
        );
      case HomeSectionType.carousel:
        return MediaCarouselSection(
          title: section.title,
          subtitle: section.subtitle,
          items: section.items,
        );
      case HomeSectionType.grid:
        return MediaGridSection(
          title: section.title,
          subtitle: section.subtitle,
          items: section.items,
        );
      case HomeSectionType.banner:
        return _buildBanner(context);
      case HomeSectionType.adBanner:
      case HomeSectionType.adCard:
        return AdBannerSection(section: section);
    }
  }

  Widget _buildQuickActions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _QuickActionCard(
          icon: Icons.folder_rounded,
          label: l10n.local_music,
          accent: colorScheme.secondary,
          onTap: () => context.go('/local-music'),
        ),
        const SizedBox(width: 14),
        _QuickActionCard(
          icon: Icons.favorite_rounded,
          label: l10n.favorites,
          accent: colorScheme.primary,
          onTap: () => context.go('/favorites'),
        ),
      ],
    );
  }

  Widget _buildBanner(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (section.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              section.subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: TactilePressSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
