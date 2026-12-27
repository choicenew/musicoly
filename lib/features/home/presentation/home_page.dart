import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/home_feed/providers/home_feed_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'widgets/home_header.dart';
import 'widgets/home_section_renderer.dart';

/// Generic Dynamic HomePage Renderer driven by HomeFeedState & Plugin Container
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeedState = ref.watch(homeFeedNotifierProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(homeFeedNotifierProvider.notifier).loadHomeFeed();
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(l10n.home),
                floating: true,
                snap: true,
                actions: [
                  IconButton(
                    tooltip: l10n.tooltip_player,
                    icon: const Icon(Icons.album_outlined),
                    onPressed: () => context.push('/player'),
                  ),
                  IconButton(
                    tooltip: l10n.tooltip_share_studio,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    onPressed: () => context.go('/share-studio?template=receipt'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => context.go('/search'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () => context.go('/settings'),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeHeader(),
                      const SizedBox(height: 16),
                      const _ViralStudioStrip(),
                      const SizedBox(height: 22),
                      ..._buildFeedContent(context, ref, homeFeedState),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFeedContent(
    BuildContext context,
    WidgetRef ref,
    HomeFeedState state,
  ) {
    switch (state) {
      case HomeFeedLoading():
        return [
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48.0),
              child: CircularProgressIndicator(),
            ),
          ),
        ];

      case HomeFeedEmpty():
        return [
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48.0),
              child: Text('No plugin content available.'),
            ),
          ),
        ];

      case HomeFeedError(message: final msg):
        return [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Failed to load feed: $msg'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(homeFeedNotifierProvider.notifier)
                        .loadHomeFeed(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ];

      case HomeFeedSuccess(sections: final sections):
        return sections.map((section) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 32.0),
            child: HomeSectionRenderer(section: section),
          );
        }).toList();
    }
  }
}

/// Tactile 2027 viral-share shortcut strip (shows clean empty/skeleton state until real stats exist).
class _ViralStudioStrip extends StatelessWidget {
  const _ViralStudioStrip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final ink = TactilePalette.ink(theme.brightness);
    final muted = TactilePalette.muted(theme.brightness);

    final items = [
      (
        template: 'receipt',
        title: l10n.card_receipt_title,
        desc: l10n.card_receipt_desc,
        badge: l10n.badge_pending,
        icon: Icons.receipt_long_rounded,
        accent: TactilePalette.vermilion,
      ),
      (
        template: 'vinyl',
        title: l10n.card_vinyl_title,
        desc: l10n.card_vinyl_desc,
        badge: l10n.badge_pending,
        icon: Icons.album_rounded,
        accent: TactilePalette.brass,
      ),
      (
        template: 'persona',
        title: l10n.card_persona_title,
        desc: l10n.card_persona_desc,
        badge: l10n.badge_no_data,
        icon: Icons.psychology_rounded,
        accent: TactilePalette.celadon,
      ),
      (
        template: 'widget',
        title: l10n.card_widget_title,
        desc: l10n.card_widget_desc,
        badge: l10n.badge_disconnected,
        icon: Icons.widgets_rounded,
        accent: const Color(0xFF5C5346),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 760 ? 4 : 2;
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            return SizedBox(
              width: itemWidth,
              child: TactilePressSurface(
                borderRadius: BorderRadius.circular(16),
                padding: const EdgeInsets.all(14),
                onTap: () =>
                    context.go('/share-studio?template=${item.template}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(item.icon, size: 18, color: item.accent),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: item.accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.badge,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: item.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

