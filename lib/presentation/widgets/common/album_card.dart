import 'package:audio_player_ui/audio_player_ui.dart';
import 'package:flutter/material.dart';
import 'package:pyro_music/core/models/album_model.dart';

/// A reusable card widget for displaying album information
class AlbumCard extends StatelessWidget {
  /// The album data to display
  final AlbumModel album;

  /// Callback when the album card is tapped
  final VoidCallback? onTap;

  /// Whether to show the album name
  final bool showName;

  /// Whether to show the artist name
  final bool showArtist;

  /// Width of the card
  final double? width;

  /// Height of the card
  final double? height;

  const AlbumCard({
    super.key,
    required this.album,
    this.onTap,
    this.showName = true,
    this.showArtist = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return JuicyAlbumCard(
      title: showName ? album.name : '',
      subtitle: showArtist && album.artistNames.isNotEmpty
          ? album.artistNames.join(', ')
          : null,
      coverImage: album.imageUrl != null ? NetworkImage(album.imageUrl!) : null,
      width: width ?? 168.0,
      height: height ?? 224.0,
      heroTag: 'album_${album.id}',
      onTap: onTap,
    );
  }
}
