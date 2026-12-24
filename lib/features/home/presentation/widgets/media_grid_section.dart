import 'package:flutter/material.dart';
import 'package:pyro_music/core/models/artist_model.dart';
import 'package:pyro_music/core/models/media_model.dart';
import 'package:pyro_music/presentation/widgets/common/artist_card.dart';

/// Responsive horizontal artist/media shelf replacing the oversized 2-column grid.
class MediaGridSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<MediaModel> items;

  const MediaGridSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          height: 162,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final item = items[index];
              if (item is ArtistModel) {
                return SizedBox(
                  width: 124,
                  child: ArtistCard(artist: item, onTap: () {}),
                );
              }
              return Container(
                width: 140,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(12),
                child: Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
