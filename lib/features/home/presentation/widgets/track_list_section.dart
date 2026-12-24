import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/core/models/ad_media_model.dart';
import 'package:pyro_music/core/models/media_model.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/presentation/widgets/common/track_tile.dart';

/// Data-driven track list section with native ad tile infiltration
class TrackListSection extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<MediaModel> items;

  const TrackListSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final tracks = items.whereType<TrackModel>().toList();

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
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
          ),
        ],
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: items.length > 6 ? 6 : items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            if (item is AdMediaModel) {
              return _buildAdTile(context, item);
            } else if (item is TrackModel) {
              return TrackTile(
                track: item,
                onTap: () {
                  ref.read(playbackStateProvider.notifier).playTracks(
                        tracks.map((t) => t.id).toList(),
                        initialIndex: tracks.indexOf(item),
                      );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildAdTile(BuildContext context, AdMediaModel ad) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () => debugPrint('[AdStream] Tapped ad tile: ${ad.id} -> ${ad.targetUrl}'),
      leading: SizedBox(
        width: 48,
        height: 48,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            color: colors.surfaceContainerHigh,
            alignment: Alignment.center,
            child: ad.imageUrl != null
                ? Image.network(
                    ad.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.auto_awesome_outlined,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  )
                : Icon(
                    Icons.auto_awesome_outlined,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
          ),
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              ad.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.4),
                width: 0.5,
              ),
            ),
            child: Text(
              ad.sponsorTag,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      subtitle: ad.description != null
          ? Text(
              ad.description!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: 16,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
