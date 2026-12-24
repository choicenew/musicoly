import 'package:flutter/material.dart';
import 'package:pyro_music/core/models/artist_model.dart';

/// Compact, polished circular artist card inspired by YesPlayMusic / Spotube.
class ArtistCard extends StatelessWidget {
  final ArtistModel artist;
  final VoidCallback? onTap;
  final bool showName;
  final double? width;
  final double? height;

  static const List<List<Color>> _avatarGradients = [
    [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    [Color(0xFF0EA5E9), Color(0xFF2563EB)],
    [Color(0xFFEC4899), Color(0xFFF43F5E)],
    [Color(0xFF10B981), Color(0xFF0D9488)],
    [Color(0xFFF59E0B), Color(0xFFEA580C)],
  ];

  const ArtistCard({
    super.key,
    required this.artist,
    this.onTap,
    this.showName = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final palette =
        _avatarGradients[artist.name.hashCode.abs() % _avatarGradients.length];
    final hasRemoteImage = artist.imageUrl != null &&
        artist.imageUrl!.isNotEmpty &&
        artist.imageUrl!.startsWith('http');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: width ?? 124,
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: palette,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.first.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: hasRemoteImage
                    ? Image.network(
                        artist.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallback(artist.name),
                      )
                    : _buildFallback(artist.name),
              ),
              if (showName) ...[
                const SizedBox(height: 10),
                Text(
                  artist.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallback(String name) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed.characters.first.toUpperCase() : '♪';
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
