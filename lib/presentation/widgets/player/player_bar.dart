import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/player/controllers/player_controller.dart';
import '../../../features/player/providers/player_state_provider.dart';

/// A frosted bottom player bar displaying the currently playing track.
class PlayerBar extends ConsumerWidget {
  /// Callback when the player bar is tapped to expand the full player.
  final VoidCallback? onTap;

  const PlayerBar({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final playerState = ref.watch(playerStateProvider);
    final playerController = ref.watch(playerControllerProvider);

    final currentTrack = playerState.currentTrack;
    final isPlaying = playerState.isPlaying;

    if (currentTrack == null) {
      return const SizedBox.shrink();
    }

    final imageUrl = currentTrack.imageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color:
                  colorScheme.surface.withValues(alpha: isDark ? 0.84 : 0.92),
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                // Rounded album art with vinyl gradient fallback
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: hasImage
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              _buildVinylFallback(colorScheme),
                          errorWidget: (_, __, ___) =>
                              _buildVinylFallback(colorScheme),
                        )
                      : _buildVinylFallback(colorScheme),
                ),
                const SizedBox(width: 12),

                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        currentTrack.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currentTrack.artistNames.isNotEmpty
                            ? currentTrack.artistNames.join(', ')
                            : '未知艺术家',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),

                // Playback controls
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous_rounded),
                      tooltip: '上一首',
                      onPressed: () {
                        debugPrint('[PlayerBar] Previous track');
                        playerController.previous();
                      },
                    ),
                    Material(
                      color: colorScheme.primary,
                      shape: const CircleBorder(),
                      elevation: 1.5,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          debugPrint(
                            isPlaying ? '[PlayerBar] Pause' : '[PlayerBar] Resume',
                          );
                          if (isPlaying) {
                            playerController.pause();
                          } else {
                            playerController.resume();
                          }
                        },
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: colorScheme.onPrimary,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next_rounded),
                      tooltip: '下一首',
                      onPressed: () {
                        debugPrint('[PlayerBar] Next track');
                        playerController.next();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVinylFallback(ColorScheme colorScheme) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Color(0xFF343440),
            Color(0xFF1D1D24),
            Color(0xFF111115),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Icon(
        Icons.music_note_rounded,
        size: 22,
        color: colorScheme.primary.withValues(alpha: 0.85),
      ),
    );
  }
}
