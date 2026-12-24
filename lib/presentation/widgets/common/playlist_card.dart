import 'package:flutter/material.dart';
import 'package:pyro_music/core/models/playlist_model.dart';
import 'package:pyro_music/generated/app_localizations.dart';

/// Polished playlist card with rich gradient cover fallbacks (no blank squares).
class PlaylistCard extends StatelessWidget {
  final PlaylistModel playlist;
  final VoidCallback? onTap;
  final bool showName;
  final bool showOwner;
  final double? width;
  final double? height;

  static const List<List<Color>> _coverGradients = [
    [Color(0xFF4F46E5), Color(0xFF9333EA)],
    [Color(0xFF0284C7), Color(0xFF06B6D4)],
    [Color(0xFFE11D48), Color(0xFFF97316)],
    [Color(0xFF059669), Color(0xFF10B981)],
    [Color(0xFF7C3AED), Color(0xFFEC4899)],
  ];

  const PlaylistCard({
    super.key,
    required this.playlist,
    this.onTap,
    this.showName = true,
    this.showOwner = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final palette =
        _coverGradients[playlist.name.hashCode.abs() % _coverGradients.length];
    final hasRemoteImage = playlist.imageUrl != null &&
        playlist.imageUrl!.isNotEmpty &&
        playlist.imageUrl!.startsWith('http');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: palette,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: palette.first.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: hasRemoteImage
                      ? Image.network(
                          playlist.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => _buildFallbackCover(),
                        )
                      : _buildFallbackCover(),
                ),
              ),
              if (showName) ...[
                const SizedBox(height: 8),
                Text(
                  playlist.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (showOwner && playlist.ownerName != null) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.by_author(playlist.ownerName ?? l10n.guest),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ] else if (playlist.totalTracks > 0) ...[
                const SizedBox(height: 2),
                Text(
                  '${playlist.totalTracks} 首曲目',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackCover() {
    return Stack(
      children: [
        Positioned(
          right: -18,
          bottom: -18,
          child: Icon(
            Icons.album_rounded,
            size: 112,
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        const Positioned(
          left: 14,
          top: 14,
          child: Icon(
            Icons.queue_music_rounded,
            size: 30,
            color: Colors.white,
          ),
        ),
        if (playlist.totalTracks > 0)
          Positioned(
            left: 14,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${playlist.totalTracks} tracks',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
