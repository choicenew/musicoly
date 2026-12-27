import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/generated/app_localizations.dart';

/// Polished tactile hero greeting header inspired by 2027 warm washi & micro-skeuomorphic craft.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final greeting = _getGreeting(l10n);
    final ink = TactilePalette.ink(theme.brightness);
    final muted = TactilePalette.muted(theme.brightness);

    return TactilePressSurface(
      borderRadius: BorderRadius.circular(20),
      enableHaptics: false,
      child: WashiPaperBackground(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 620;
              final iconBox = Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? TactilePalette.vermilion.withValues(alpha: 0.9)
                      : TactilePalette.vermilion,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: TactilePalette.vermilion.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              );

              final greetingColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.home_subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: muted,
                    ),
                  ),
                ],
              );

              final shareBtn = FilledButton.icon(
                onPressed: () => context.go('/share-studio?template=receipt'),
                icon: const Icon(Icons.receipt_long_rounded, size: 17),
                label: Text(l10n.action_share_studio),
                style: FilledButton.styleFrom(
                  backgroundColor: TactilePalette.vermilion,
                  foregroundColor: Colors.white,
                ),
              );

              final storeBtn = FilledButton.tonalIcon(
                onPressed: () => context.go('/plugins'),
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: Text(l10n.action_js_store),
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? TactilePalette.obsidianInkDark.withValues(alpha: 0.08)
                      : TactilePalette.washiLight,
                  foregroundColor: ink,
                  side: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : const Color(0xFFD5CCB8),
                    width: 1,
                  ),
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        iconBox,
                        const SizedBox(width: 14),
                        Expanded(child: greetingColumn),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [shareBtn, storeBtn],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  iconBox,
                  const SizedBox(width: 16),
                  Expanded(child: greetingColumn),
                  const SizedBox(width: 10),
                  shareBtn,
                  const SizedBox(width: 8),
                  storeBtn,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _getGreeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return l10n.good_morning;
    } else if (hour < 17) {
      return l10n.good_afternoon;
    } else {
      return l10n.good_evening;
    }
  }
}

