import 'package:audio_player_hub/audio_player_hub.dart';
import 'package:audio_player_protocol/audio_player_protocol.dart';
import 'package:flutter/material.dart';

/// Anti-glare, high-contrast, large-typography car head-unit UI.
class CarModeView extends StatelessWidget {
  final String trackTitle;
  final String artistName;
  final Stream<PlaybackStateEntity>? playbackStateStream;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onExit;

  const CarModeView({
    super.key,
    this.trackTitle = 'Musicoly Car Audio',
    this.artistName = 'Ready to Play',
    this.playbackStateStream,
    this.onPrevious,
    this.onNext,
    this.onExit,
  });

  static const Color _bgAntiGlare = Color(0xFF000000);
  static const Color _surfaceAntiGlare = Color(0xFF141414);
  static const Color _primaryContrast = Color(0xFFFFFFFF);
  static const Color _secondaryContrast = Color(0xFFB8C4CC);
  static const Color _accentHighVis = Color(0xFF00E5FF);

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final hub = AudioPlayerHub();

    return Scaffold(
      backgroundColor: _bgAntiGlare,
      body: SafeArea(
        child: StreamBuilder<PlaybackStateEntity>(
          stream: playbackStateStream,
          initialData: hub.currentState,
          builder: (context, snapshot) {
            final state = snapshot.data ?? hub.currentState;
            final isPlaying = state.status == PlaybackStatus.playing;
            final totalMs = state.duration.inMilliseconds;
            final posMs = state.position.inMilliseconds;
            final progress = totalMs > 0 ? (posMs / totalMs).clamp(0.0, 1.0) : 0.0;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.directions_car_filled,
                            color: _accentHighVis,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'CAR MODE',
                            style: TextStyle(
                              color: _accentHighVis,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 56,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryContrast,
                            side: const BorderSide(color: _primaryContrast, width: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            debugPrint('[CarModeView] Exit Car Mode');
                            if (onExit != null) {
                              onExit!();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                          icon: const Icon(Icons.close, size: 28),
                          label: const Text(
                            'EXIT',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    trackTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _primaryContrast,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _secondaryContrast,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 14,
                      backgroundColor: _surfaceAntiGlare,
                      valueColor: const AlwaysStoppedAnimation<Color>(_accentHighVis),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(state.position),
                        style: const TextStyle(
                          color: _primaryContrast,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _formatDuration(state.duration),
                        style: const TextStyle(
                          color: _secondaryContrast,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CarControlButton(
                        icon: Icons.skip_previous_rounded,
                        label: 'PREV',
                        size: 84,
                        iconSize: 48,
                        backgroundColor: _surfaceAntiGlare,
                        foregroundColor: _primaryContrast,
                        onPressed: () {
                          debugPrint('[CarModeView] Previous');
                          onPrevious?.call();
                        },
                      ),
                      _CarControlButton(
                        icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        label: isPlaying ? 'PAUSE' : 'PLAY',
                        size: 112,
                        iconSize: 64,
                        backgroundColor: _accentHighVis,
                        foregroundColor: _bgAntiGlare,
                        onPressed: () {
                          if (isPlaying) {
                            debugPrint('[CarModeView] Pause');
                            hub.pause();
                          } else {
                            debugPrint('[CarModeView] Resume');
                            hub.resume();
                          }
                        },
                      ),
                      _CarControlButton(
                        icon: Icons.skip_next_rounded,
                        label: 'NEXT',
                        size: 84,
                        iconSize: 48,
                        backgroundColor: _surfaceAntiGlare,
                        foregroundColor: _primaryContrast,
                        onPressed: () {
                          debugPrint('[CarModeView] Next');
                          onNext?.call();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CarControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  const _CarControlButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.iconSize,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(
          side: BorderSide(color: Color(0xFF2E2E2E), width: 2),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: iconSize,
              color: foregroundColor,
            ),
          ),
        ),
      ),
    );
  }
}
