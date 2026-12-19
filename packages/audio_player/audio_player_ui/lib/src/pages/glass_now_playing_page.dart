import 'dart:ui';

import 'package:audio_player_hub/audio_player_hub.dart';
import 'package:audio_player_protocol/audio_player_protocol.dart';
import 'package:flutter/material.dart';

/// A single timestamped lyric line for [GlassNowPlayingPage].
class GlassLyricLine {
  final Duration timestamp;
  final String text;
  final String? translation;

  const GlassLyricLine({
    required this.timestamp,
    required this.text,
    this.translation,
  });
}

/// Glassmorphic split-screen Now Playing page inspired by YesPlayMusic & Feishin.
///
/// Features:
/// - Blurred album cover backdrop with dark scrim
/// - Left panel: album artwork, track metadata, seekable progress bar, and
///   frosted-glass playback controls
/// - Right panel: auto-scrolling synchronized lyrics with tap-to-seek
class GlassNowPlayingPage extends StatefulWidget {
  final String trackTitle;
  final String artistName;
  final String? albumName;
  final String? coverUrl;
  final List<GlassLyricLine> lyrics;
  final Stream<PlaybackStateEntity>? playbackStateStream;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onClose;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;

  const GlassNowPlayingPage({
    super.key,
    this.trackTitle = 'Unknown Track',
    this.artistName = 'Unknown Artist',
    this.albumName,
    this.coverUrl,
    this.lyrics = const [],
    this.playbackStateStream,
    this.onPrevious,
    this.onNext,
    this.onClose,
    this.onToggleFavorite,
    this.isFavorite = false,
  });

  @override
  State<GlassNowPlayingPage> createState() => _GlassNowPlayingPageState();
}

class _GlassNowPlayingPageState extends State<GlassNowPlayingPage> {
  final ScrollController _lyricsScrollController = ScrollController();
  int _activeLyricIndex = -1;
  bool _isDraggingSeek = false;
  double _dragSeekValue = 0.0;

  @override
  void dispose() {
    _lyricsScrollController.dispose();
    super.dispose();
  }

  int _findActiveLyricIndex(Duration position) {
    if (widget.lyrics.isEmpty) return -1;
    int active = -1;
    for (int i = 0; i < widget.lyrics.length; i++) {
      if (position >= widget.lyrics[i].timestamp) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }

  void _syncLyricsScroll(int newIndex) {
    if (newIndex == _activeLyricIndex || newIndex < 0) return;
    _activeLyricIndex = newIndex;
    if (!_lyricsScrollController.hasClients) return;

    const estimatedItemHeight = 64.0;
    final targetOffset = (newIndex * estimatedItemHeight - 160.0).clamp(
      0.0,
      _lyricsScrollController.position.maxScrollExtent,
    );

    _lyricsScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final hub = AudioPlayerHub();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D13),
      body: StreamBuilder<PlaybackStateEntity>(
        stream: widget.playbackStateStream,
        initialData: hub.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data ?? hub.currentState;
          final isPlaying = state.status == PlaybackStatus.playing;
          final totalMs = state.duration.inMilliseconds;
          final posMs = state.position.inMilliseconds;
          final progress = totalMs > 0 ? (posMs / totalMs).clamp(0.0, 1.0) : 0.0;

          final nextLyricIndex = _findActiveLyricIndex(state.position);
          if (nextLyricIndex != _activeLyricIndex) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _syncLyricsScroll(nextLyricIndex);
            });
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              _buildBlurredBackdrop(),
              SafeArea(
                child: Column(
                  children: [
                    _buildTopBar(context),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 720;
                          if (isWide) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _buildLeftPlayerPanel(
                                      hub: hub,
                                      state: state,
                                      isPlaying: isPlaying,
                                      progress: progress,
                                    ),
                                  ),
                                  const SizedBox(width: 32),
                                  Expanded(
                                    flex: 6,
                                    child: _buildRightLyricsPanel(hub),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                            child: Column(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildLeftPlayerPanel(
                                    hub: hub,
                                    state: state,
                                    isPlaying: isPlaying,
                                    progress: progress,
                                    compact: true,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  flex: 4,
                                  child: _buildRightLyricsPanel(hub),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBlurredBackdrop() {
    final hasCover = widget.coverUrl != null && widget.coverUrl!.isNotEmpty;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasCover)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
            child: Image.network(
              widget.coverUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildFallbackGradient(),
            ),
          )
        else
          _buildFallbackGradient(),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.68),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A2238),
            Color(0xFF2B1B3D),
            Color(0xFF0E131F),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
            color: Colors.white.withValues(alpha: 0.9),
            onPressed: () {
              debugPrint('GlassNowPlayingPage: close pressed');
              if (widget.onClose != null) {
                widget.onClose!();
              } else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          Text(
            'NOW PLAYING',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.0,
            ),
          ),
          IconButton(
            icon: Icon(
              widget.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: widget.isFavorite ? const Color(0xFFFF4D6D) : Colors.white.withValues(alpha: 0.85),
            ),
            onPressed: widget.onToggleFavorite,
          ),
        ],
      ),
    );
  }

  Widget _buildLeftPlayerPanel({
    required AudioPlayerHub hub,
    required PlaybackStateEntity state,
    required bool isPlaying,
    required double progress,
    bool compact = false,
  }) {
    final artworkSize = compact ? 160.0 : 280.0;
    final sliderValue = _isDraggingSeek ? _dragSeekValue : progress;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: artworkSize,
          height: artworkSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.coverUrl != null && widget.coverUrl!.isNotEmpty
              ? Image.network(
                  widget.coverUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildArtworkPlaceholder(artworkSize),
                )
              : _buildArtworkPlaceholder(artworkSize),
        ),
        SizedBox(height: compact ? 14 : 28),
        Text(
          widget.trackTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 20 : 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.albumName != null && widget.albumName!.isNotEmpty
              ? '${widget.artistName} — ${widget.albumName}'
              : widget.artistName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: compact ? 13 : 15,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: compact ? 10 : 22),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.22),
            thumbColor: Colors.white,
          ),
          child: Slider(
            value: sliderValue.clamp(0.0, 1.0),
            onChanged: (value) {
              setState(() {
                _isDraggingSeek = true;
                _dragSeekValue = value;
              });
            },
            onChangeEnd: (value) {
              setState(() {
                _isDraggingSeek = false;
              });
              final targetMs = (state.duration.inMilliseconds * value).round();
              debugPrint('GlassNowPlayingPage: seek to ${targetMs}ms');
              hub.seek(Duration(milliseconds: targetMs));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(state.position),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                ),
              ),
              Text(
                _formatDuration(state.duration),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 8 : 18),
        _buildGlassControlsPill(hub, isPlaying),
      ],
    );
  }

  Widget _buildArtworkPlaceholder(double size) {
    return Container(
      color: Colors.white.withValues(alpha: 0.08),
      child: Icon(
        Icons.music_note_rounded,
        size: size * 0.4,
        color: Colors.white.withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildGlassControlsPill(AudioPlayerHub hub, bool isPlaying) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded, size: 32),
                color: Colors.white,
                onPressed: widget.onPrevious,
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: IconButton(
                  iconSize: 34,
                  color: const Color(0xFF11131A),
                  icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  onPressed: () {
                    if (isPlaying) {
                      hub.pause();
                    } else {
                      hub.resume();
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded, size: 32),
                color: Colors.white,
                onPressed: widget.onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRightLyricsPanel(AudioPlayerHub hub) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 1,
            ),
          ),
          child: widget.lyrics.isEmpty
              ? Center(
                  child: Text(
                    'No synchronized lyrics available',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 16,
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _lyricsScrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                  itemCount: widget.lyrics.length,
                  itemBuilder: (context, index) {
                    final line = widget.lyrics[index];
                    final isActive = index == _activeLyricIndex;

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        debugPrint('GlassNowPlayingPage: lyric tap seek ${line.timestamp}');
                        hub.seek(line.timestamp);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 260),
                              style: TextStyle(
                                color: isActive
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.42),
                                fontSize: isActive ? 22 : 17,
                                fontWeight:
                                    isActive ? FontWeight.w700 : FontWeight.w500,
                                height: 1.35,
                              ),
                              child: Text(line.text),
                            ),
                            if (line.translation != null &&
                                line.translation!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                line.translation!,
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : Colors.white.withValues(alpha: 0.32),
                                  fontSize: isActive ? 15 : 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
