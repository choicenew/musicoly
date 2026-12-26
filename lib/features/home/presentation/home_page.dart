import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/home_feed/providers/home_feed_provider.dart';
import 'widgets/home_header.dart';
import 'widgets/home_section_renderer.dart';

/// Generic Dynamic HomePage Renderer driven by HomeFeedState & Plugin Container
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeedState = ref.watch(homeFeedNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(homeFeedNotifierProvider.notifier).loadHomeFeed();
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: const Text('首页'),
                floating: true,
                snap: true,
                actions: [
                  IconButton(
                    tooltip: '音乐画报工坊',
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

/// Tactile 2027 viral-share shortcut strip with rolling odometer digits.
class _ViralStudioStrip extends StatelessWidget {
  const _ViralStudioStrip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = TactilePalette.ink(theme.brightness);
    final muted = TactilePalette.muted(theme.brightness);

    const items = [
      (
        template: 'receipt',
        title: '听歌小票',
        desc: '热敏撕纸 · 一键晒图',
        stat: 1248.0,
        suffix: ' 首',
        icon: Icons.receipt_long_rounded,
        accent: TactilePalette.vermilion,
      ),
      (
        template: 'vinyl',
        title: '黑胶画报',
        desc: '唱片纹理 · 策展排版',
        stat: 33.3,
        suffix: ' RPM',
        icon: Icons.album_rounded,
        accent: TactilePalette.brass,
      ),
      (
        template: 'persona',
        title: '听歌人格',
        desc: '深夜黑胶收藏家',
        stat: 8.0,
        suffix: '% 稀有',
        icon: Icons.psychology_rounded,
        accent: TactilePalette.celadon,
      ),
      (
        template: 'widget',
        title: '锁屏小组件',
        desc: '桌面美学 · 预览导出',
        stat: 86.5,
        suffix: 'h',
        icon: Icons.widgets_rounded,
        accent: Color(0xFF4F5D75),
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
                        RollingDigitsText(
                          value: item.stat,
                          fractionDigits: item.stat % 1 == 0 ? 0 : 1,
                          suffix: item.suffix,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: item.accent,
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

