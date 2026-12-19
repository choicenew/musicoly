import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

/// OSD message types modeled after IINA's `OSDType` and `OSDMessage`.
enum IinaOsdType {
  normal,
  withProgress,
  withPosition,
}

/// Data model for a transient On-Screen Display (OSD) notification.
class IinaOsdMessage {
  final IconData icon;
  final String title;
  final String? subtitle;
  final double? progress;
  final IinaOsdType type;

  const IinaOsdMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    this.progress,
    this.type = IinaOsdType.normal,
  });

  factory IinaOsdMessage.seek({
    required Duration position,
    required Duration duration,
    Duration? delta,
  }) {
    final double ratio = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final String posStr = _formatDuration(position);
    final String durStr = _formatDuration(duration);
    final String? deltaStr = delta == null
        ? null
        : '${delta.isNegative ? '-' : '+'}${_formatDuration(delta.abs())}';

    return IinaOsdMessage(
      icon: delta != null && delta.isNegative
          ? Icons.fast_rewind_rounded
          : Icons.fast_forward_rounded,
      title: '$posStr / $durStr',
      subtitle: deltaStr,
      progress: ratio,
      type: IinaOsdType.withPosition,
    );
  }

  factory IinaOsdMessage.volume(double volume) {
    final double clamped = volume.clamp(0.0, 1.0);
    final int percent = (clamped * 100).round();
    final IconData icon;
    if (clamped <= 0.001) {
      icon = Icons.volume_off_rounded;
    } else if (clamped < 0.5) {
      icon = Icons.volume_down_rounded;
    } else {
      icon = Icons.volume_up_rounded;
    }

    return IinaOsdMessage(
      icon: icon,
      title: '$percent%',
      subtitle: 'Volume',
      progress: clamped,
      type: IinaOsdType.withProgress,
    );
  }

  static String _formatDuration(Duration d) {
    final int totalSeconds = d.inSeconds.abs();
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// IINA-inspired translucent floating capsule HUD with gesture-driven
/// horizontal seek and vertical volume overlays.
class IinaGesturePlayerHud extends StatefulWidget {
  final String title;
  final String artist;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double volume;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<double>? onVolumeChanged;
  final Widget? child;
  final Duration osdDisplayDuration;

  const IinaGesturePlayerHud({
    super.key,
    required this.title,
    required this.artist,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.volume,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
    this.onSeek,
    this.onVolumeChanged,
    this.child,
    this.osdDisplayDuration = const Duration(milliseconds: 1200),
  });

  @override
  State<IinaGesturePlayerHud> createState() => _IinaGesturePlayerHudState();
}

class _IinaGesturePlayerHudState extends State<IinaGesturePlayerHud> {
  IinaOsdMessage? _activeOsd;
  Timer? _osdTimer;
  bool _hudVisible = true;

  // Gesture tracking state
  double _dragStartX = 0.0;
  Duration _dragStartPosition = Duration.zero;
  Duration? _pendingSeekPosition;

  double _dragStartY = 0.0;
  double _dragStartVolume = 0.0;

  @override
  void dispose() {
    _osdTimer?.cancel();
    super.dispose();
  }

  void _showOsd(IinaOsdMessage message) {
    _osdTimer?.cancel();
    setState(() {
      _activeOsd = message;
    });
    _osdTimer = Timer(widget.osdDisplayDuration, () {
      if (mounted) {
        setState(() {
          _activeOsd = null;
        });
      }
    });
  }

  void _handleHorizontalDragStart(DragStartDetails details) {
    _dragStartX = details.localPosition.dx;
    _dragStartPosition = widget.position;
    _pendingSeekPosition = widget.position;
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (widget.duration.inMilliseconds <= 0) return;
    final double width = context.size?.width ?? 400.0;
    final double dx = details.localPosition.dx - _dragStartX;
    // Full width swipe = 90 seconds seek range (or full duration if shorter).
    final double maxSeekSeconds =
        (widget.duration.inSeconds.toDouble()).clamp(10.0, 90.0);
    final double deltaSeconds = (dx / width) * maxSeekSeconds;
    final Duration delta = Duration(milliseconds: (deltaSeconds * 1000).round());
    final int targetMs = (_dragStartPosition.inMilliseconds + delta.inMilliseconds)
        .clamp(0, widget.duration.inMilliseconds);
    final Duration target = Duration(milliseconds: targetMs);

    _pendingSeekPosition = target;
    _showOsd(
      IinaOsdMessage.seek(
        position: target,
        duration: widget.duration,
        delta: delta,
      ),
    );
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final Duration? target = _pendingSeekPosition;
    _pendingSeekPosition = null;
    if (target != null) {
      debugPrint('IinaGesturePlayerHud: seek to ${target.inMilliseconds}ms');
      widget.onSeek?.call(target);
    }
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    _dragStartY = details.localPosition.dy;
    _dragStartVolume = widget.volume;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    final double height = context.size?.height ?? 300.0;
    final double dy = _dragStartY - details.localPosition.dy;
    final double delta = dy / (height * 0.65);
    final double nextVolume = (_dragStartVolume + delta).clamp(0.0, 1.0);

    _showOsd(IinaOsdMessage.volume(nextVolume));
    widget.onVolumeChanged?.call(nextVolume);
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    debugPrint('IinaGesturePlayerHud: volume gesture ended');
  }

  @override
  Widget build(BuildContext context) {
    final double progress = widget.duration.inMilliseconds > 0
        ? (widget.position.inMilliseconds / widget.duration.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        setState(() {
          _hudVisible = !_hudVisible;
        });
      },
      onHorizontalDragStart: _handleHorizontalDragStart,
      onHorizontalDragUpdate: _handleHorizontalDragUpdate,
      onHorizontalDragEnd: _handleHorizontalDragEnd,
      onVerticalDragStart: _handleVerticalDragStart,
      onVerticalDragUpdate: _handleVerticalDragUpdate,
      onVerticalDragEnd: _handleVerticalDragEnd,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.child != null) widget.child!,
          if (_activeOsd != null)
            Positioned(
              top: 24.0,
              child: _IinaOsdCapsule(message: _activeOsd!),
            ),
          if (_hudVisible)
            Positioned(
              bottom: 24.0,
              child: _IinaFloatingCapsuleBar(
                title: widget.title,
                artist: widget.artist,
                isPlaying: widget.isPlaying,
                progress: progress,
                onPlayPause: widget.onPlayPause,
                onNext: widget.onNext,
                onPrevious: widget.onPrevious,
              ),
            ),
        ],
      ),
    );
  }
}

class _IinaOsdCapsule extends StatelessWidget {
  final IinaOsdMessage message;

  const _IinaOsdCapsule({required this.message});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
        child: Container(
          constraints: const BoxConstraints(minWidth: 160.0, maxWidth: 280.0),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(message.icon, color: Colors.white, size: 18.0),
                  const SizedBox(width: 8.0),
                  Flexible(
                    child: Text(
                      message.title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              if (message.subtitle != null) ...[
                const SizedBox(height: 2.0),
                Text(
                  message.subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              if (message.progress != null &&
                  message.type != IinaOsdType.normal) ...[
                const SizedBox(height: 8.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: LinearProgressIndicator(
                    value: message.progress,
                    minHeight: 4.0,
                    backgroundColor: Colors.white.withValues(alpha: 0.20),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IinaFloatingCapsuleBar extends StatelessWidget {
  final String title;
  final String artist;
  final bool isPlaying;
  final double progress;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const _IinaFloatingCapsuleBar({
    required this.title,
    required this.artist,
    required this.isPlaying,
    required this.progress,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(32.0),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded, color: Colors.white),
                    onPressed: onPrevious,
                  ),
                  IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 28.0,
                    ),
                    onPressed: onPlayPause,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white),
                    onPressed: onNext,
                  ),
                  const SizedBox(width: 12.0),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.0,
                          ),
                        ),
                        Text(
                          artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.70),
                            fontSize: 11.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4.0),
              SizedBox(
                width: 240.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2.0),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3.0,
                    backgroundColor: Colors.white.withValues(alpha: 0.20),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
