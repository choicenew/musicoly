import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:pyro_music/features/playlist/providers/playlist_provider.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/presentation/widgets/player/player_controls.dart';
import 'package:pyro_music/features/player/providers/sleep_timer_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'package:pyro_music/features/lyric/controllers/lyric_controller.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/core/models/playback_state.dart';

import 'package:pyro_music/features/player/presentation/widgets/player_progress_bar.dart';
import 'package:pyro_music/features/player/presentation/widgets/player_artwork.dart';
import 'package:pyro_music/features/player/presentation/widgets/player_header.dart';
import 'package:pyro_music/features/player/presentation/widgets/player_queue_sheet.dart';
import 'package:pyro_music/features/player/presentation/widgets/audio_effects_dialog.dart';
import 'package:pyro_music/features/player/presentation/widgets/share_to_device_dialog.dart';
import 'package:pyro_music/features/player/presentation/widgets/ambient_mesh_background.dart';
import 'package:pyro_music/features/lyric/presentation/widgets/synced_lyrics_widget.dart';
import 'package:pyro_music/features/lyric/presentation/widgets/plain_lyrics_widget.dart';
import 'package:pyro_music/core/design/tactile_haptics.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/core/design/tactile_music_widgets.dart';


/// 全屏播放器页面
class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({super.key});

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  bool _showLyrics = false;

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerStateProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final track = playerState.currentTrack;
    final l10n = AppLocalizations.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = TactilePalette.paper(Theme.of(context).brightness);
    final ink = TactilePalette.ink(Theme.of(context).brightness);
    final muted = TactilePalette.muted(Theme.of(context).brightness);

    final durationMs = playbackState.duration.inMilliseconds;
    final positionMs = playbackState.position.inMilliseconds;
    final progress = durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: ink, size: 28),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      track?.albumName ?? 'NOW PLAYING',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: muted,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '歌词',
                    icon: Icon(
                      _showLyrics ? Icons.album_rounded : Icons.lyrics_rounded,
                      color: _showLyrics ? TactilePalette.vermilion : ink,
                    ),
                    onPressed: () {
                      TactileHaptics.detent();
                      setState(() => _showLyrics = !_showLyrics);
                    },
                  ),
                ],
              ),
            ),

            // Centerpiece: 3D Acrylic CD Case or Synced Lyrics
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: _showLyrics
                    ? Padding(
                        key: const ValueKey('lyrics'),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: _buildLyricsView(),
                      )
                    : Center(
                        key: const ValueKey('cd'),
                        child: AcrylicCdCase(
                          size: MediaQuery.sizeOf(context).shortestSide.clamp(190.0, 260.0),
                          isPlaying: playerState.isPlaying,
                          labelText: track?.name ?? 'Musicoly',
                          artwork: track?.imageUrl != null && track!.imageUrl!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: track.imageUrl!,
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                      ),
              ),
            ),

            // Track Info + Waveform Scrubber + Tactile Controls
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  child: Column(
                    children: [
                      Text(
                        track?.name ?? l10n.no_track_playing,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        track != null && track.artistNames.isNotEmpty
                            ? track.artistNames.join(', ')
                            : l10n.player_empty_hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, color: muted),
                      ),
                      const SizedBox(height: 22),

                      // Chime / Shamim inspired vertical waveform progress bar
                      WaveformProgressBar(
                        progress: progress,
                        activeColor: TactilePalette.vermilion,
                        barCount: 44,
                        onSeek: durationMs > 0
                            ? (v) {
                                final ms = (v * durationMs).round();
                                ref.read(playbackStateProvider.notifier).seekTo(Duration(milliseconds: ms));
                              }
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(playbackState.position),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: muted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            _formatDuration(playbackState.duration),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: muted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                  // Transport Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TactilePressSurface(
                        borderRadius: BorderRadius.circular(999),
                        padding: const EdgeInsets.all(14),
                        onTap: track == null
                            ? null
                            : () => ref.read(playerStateProvider.notifier).previous(),
                        child: Icon(Icons.skip_previous_rounded, color: ink, size: 26),
                      ),
                      const SizedBox(width: 24),
                      GestureDetector(
                        onTap: track == null
                            ? null
                            : () {
                                TactileHaptics.vinylDrop();
                                if (playerState.isPlaying) {
                                  ref.read(playerStateProvider.notifier).pause();
                                } else {
                                  ref.read(playerStateProvider.notifier).resume();
                                }
                              },
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: isDark ? TactilePalette.obsidianInkDark : const Color(0xFF18181B),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: TactilePalette.vermilion.withValues(alpha: 0.25),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            playerState.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: isDark ? const Color(0xFF18181B) : Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      TactilePressSurface(
                        borderRadius: BorderRadius.circular(999),
                        padding: const EdgeInsets.all(14),
                        onTap: track == null
                            ? null
                            : () => ref.read(playerStateProvider.notifier).next(),
                        child: Icon(Icons.skip_next_rounded, color: ink, size: 26),
                      ),
                    ],
                  ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

  }

  void _showMoreOptions(BuildContext context, TrackModel track, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.devices),
                title: const Text('跨设备 / 局域网设备分享'),
                subtitle: const Text('通过二维码或 HTTP 链接向手机/TV同步播放'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => ShareToDeviceDialog(currentTrack: track),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.equalizer),
                title: const Text('音效中枢 (Equalizer & Reverb)'),
                onTap: () {
                  Navigator.pop(context);
                  _showEqualizer(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer),
                title: Text(l10n.sleep_timer),
                subtitle: ref.watch(sleepTimerProvider).isActive
                    ? Text(l10n.minutes_remaining(ref.watch(sleepTimerProvider).remainingTime.inMinutes.toString()))
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  _showSleepTimerDialog(context, ref);
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: Text(l10n.add_to_playlist),
                onTap: () {
                  Navigator.pop(context);
                  _showPlaylistPicker(context, track, ref);
                },
              ),
              ListTile(
                leading: const Icon(Icons.album),
                title: Text(l10n.go_to_album),
                onTap: () {
                  Navigator.pop(context);
                  if (track.albumId != null) {
                    context.push('/album/${track.albumId}');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(l10n.go_to_artist),
                onTap: () {
                  Navigator.pop(context);
                  if (track.artistIds.length > 1) {
                    _showArtistPicker(context, track);
                  } else if (track.artistIds.isNotEmpty) {
                    context.push('/artist/${track.artistIds.first}');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.track_details),
                onTap: () {
                  Navigator.pop(context);
                  _showTrackDetails(context, track);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEqualizer(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AudioEffectsDialog(),
    );
  }


  void _showSleepTimerDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final minutes = [10, 15, 30, 45, 60, 90];
    
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n.sleep_timer,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...minutes.map((m) => ListTile(
                title: Text('$m ${l10n.minutes}'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).startTimer(Duration(minutes: m));
                  Navigator.pop(context);
                },
              )),
              ListTile(
                title: Text(l10n.cancel_timer),
                textColor: Colors.red,
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).cancelTimer();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlaylistPicker(BuildContext context, TrackModel track, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final playlistService = ref.read(playlistServiceProvider);
    
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return FutureBuilder<List<dynamic>>(
          future: playlistService.getUserPlaylists(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            
            if (snapshot.hasError) {
              return SizedBox(
                height: 200,
                child: Center(child: Text('Error: ${snapshot.error}')),
              );
            }
            
            final playlists = snapshot.data ?? [];
            if (playlists.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(child: Text(l10n.no_results_found('Playlists'))),
              );
            }
            
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      l10n.add_to_playlist,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: playlists.length,
                      itemBuilder: (context, index) {
                        final playlist = playlists[index];
                        return ListTile(
                          leading: const Icon(Icons.playlist_play),
                          title: Text(playlist.name),
                          onTap: () async {
                            final success = await playlistService.addTracksToPlaylist(
                              playlistId: playlist.id, 
                              trackIds: [track.id],
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(success 
                                    ? l10n.added_to_playlist 
                                    : 'Failed to add track to playlist'
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showArtistPicker(BuildContext context, TrackModel track) {
    final l10n = AppLocalizations.of(context);
    
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n.go_to_artist,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: track.artistIds.length,
                  itemBuilder: (context, index) {
                    final artistId = track.artistIds[index];
                    final artistName = track.artistNames.length > index 
                        ? track.artistNames[index] 
                        : 'Unknown Artist';
                        
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(artistName),
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/artist/$artistId');
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTrackDetails(BuildContext context, TrackModel track) {
    final l10n = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.details),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(l10n.title, track.name),
            _detailRow(l10n.artist, track.artistNames.join(', ')),
            if (track.albumName != null) _detailRow(l10n.album, track.albumName!),
            _detailRow(l10n.duration, _formatDuration(Duration(milliseconds: track.durationMs))),
            _detailRow('ID', track.id),
            _detailRow('Platform', track.platform),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  Widget _buildBackground(String? imageUrl) {
    return AmbientMeshBackground(
      primaryColor: Theme.of(context).colorScheme.primary,
      secondaryColor: Theme.of(context).colorScheme.secondary,
      child: Stack(
        children: [
          if (imageUrl != null)
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(color: Colors.black),
              ),
            )
          else
            Container(color: Colors.black),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 45, sigmaY: 45),
              child: Container(
                color: Colors.black.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildLyricsView() {
    final l10n = AppLocalizations.of(context);
    final lyricController = ref.watch(LyricController.provider);
    final muted = TactilePalette.muted(Theme.of(context).brightness);
    
    return ValueListenableBuilder(
      valueListenable: lyricController.currentLyrics,
      builder: (context, lyrics, _) {
        if (lyrics == null) {
          return Center(
            child: Text(
              l10n.no_lyrics_found,
              style: TextStyle(color: muted),
            ),
          );
        }
        
        return lyricController.showSyncedLyrics.value
            ? SyncedLyricsWidget(lyrics: lyrics)
            : PlainLyricsWidget(lyrics: lyrics);
      },
    );
  }

  Widget _buildBottomActions(BuildContext context, AppLocalizations l10n) {
    final sleepTimer = ref.watch(sleepTimerProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(
          icon: Icon(_showLyrics ? Icons.lyrics : Icons.lyrics_outlined),
          color: _showLyrics ? Theme.of(context).colorScheme.primary : Colors.white70,
          onPressed: () => setState(() => _showLyrics = !_showLyrics),
          tooltip: l10n.lyrics,
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.timer_outlined),
              color: sleepTimer.isActive ? Theme.of(context).colorScheme.primary : Colors.white70,
              onPressed: () => _showSleepTimerDialog(context, ref),
              tooltip: l10n.sleep_timer,
            ),
            if (sleepTimer.isActive)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${sleepTimer.remainingTime.inMinutes}',
                    style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.equalizer_outlined),
          color: Colors.white70,
          onPressed: () => _showEqualizer(context),
          tooltip: l10n.equalizer,
        ),
        IconButton(
          icon: const Icon(Icons.playlist_play),
          color: Colors.white70,
          onPressed: () => _showQueue(context),
          tooltip: l10n.queue,
        ),
      ],
    );
  }

  void _showQueue(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.7,
        child: PlayerQueueSheet(),
      ),
    );
  }
}
