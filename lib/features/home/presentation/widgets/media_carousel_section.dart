import 'package:flutter/material.dart';
import 'package:pyro_music/core/models/ad_media_model.dart';
import 'package:pyro_music/core/models/album_model.dart';
import 'package:pyro_music/core/models/artist_model.dart';
import 'package:pyro_music/core/models/media_model.dart';
import 'package:pyro_music/core/models/playlist_model.dart';
import 'package:pyro_music/presentation/widgets/common/album_card.dart';
import 'package:pyro_music/presentation/widgets/common/artist_card.dart';
import 'package:pyro_music/presentation/widgets/common/playlist_card.dart';

/// Data-driven horizontal media carousel section
class MediaCarouselSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<MediaModel> items;

  const MediaCarouselSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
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
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 190,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 150,
                  child: _buildItemCard(context, item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, MediaModel item) {
    if (item is AdMediaModel) {
      return _buildAdCard(context, item);
    } else if (item is AlbumModel) {
      return AlbumCard(album: item, onTap: () {});
    } else if (item is ArtistModel) {
      return ArtistCard(artist: item, onTap: () {});
    } else if (item is PlaylistModel) {
      return PlaylistCard(playlist: item, onTap: () {});
    }
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(item.name, textAlign: TextAlign.center),
    );
  }

  Widget _buildAdCard(BuildContext context, AdMediaModel ad) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.4),
          width: 0.5,
        ),
      ),
      child: Text(
        ad.sponsorTag,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.onSurfaceVariant,
          fontSize: 9,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    );

    if (ad.cardShape == AdCardShape.circle) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => debugPrint('[AdStream] Tapped ad: ${ad.id} -> ${ad.targetUrl}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipOval(
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          border: Border.all(
                            color: colors.outlineVariant.withValues(alpha: 0.3),
                            width: 0.5,
                          ),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: ad.imageUrl != null
                            ? Image.network(
                                ad.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.auto_awesome_outlined,
                                  size: 28,
                                  color: colors.onSurfaceVariant,
                                ),
                              )
                            : Icon(
                                Icons.auto_awesome_outlined,
                                size: 28,
                                color: colors.onSurfaceVariant,
                              ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: badge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ad.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (ad.description != null)
              Text(
                ad.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
          ],
        ),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => debugPrint('[AdStream] Tapped ad: ${ad.id} -> ${ad.targetUrl}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.3),
                        width: 0.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: ad.imageUrl != null
                        ? Image.network(
                            ad.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.headphones_outlined,
                              size: 28,
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        : Icon(
                            Icons.headphones_outlined,
                            size: 28,
                            color: colors.onSurfaceVariant,
                          ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: badge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ad.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (ad.description != null)
            Text(
              ad.description!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }
}
