import 'dart:ui';

import 'package:desktop_kit_protocol/desktop_kit_protocol.dart';
import 'package:flutter/material.dart';

/// Compact frosted desktop mini-player window with rounded album art (and a
/// vinyl gradient fallback), title/artist readout, thin interactive seek bar,
/// transport controls, mute/volume control, pin-on-top toggle, and
/// expand-to-main-window action.
class MiniPlayerWindow extends StatefulWidget {
  final String title;
  final String artist;
  final Widget? albumArt;
  final bool isPlaying;
  final double? progress;
  final DesktopWindowState windowState;
  final double volume;
  final bool isMuted;
  final Color? accentColor;
  final String? positionLabel;
  final String? durationLabel;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<double>? onSeek;
  final ValueChanged<double>? onVolumeChanged;
  final VoidCallback? onToggleMute;
  final VoidCallback? onToggleAlwaysOnTop;
  final VoidCallback? onExpand;
  final VoidCallback? onClose;

  const MiniPlayerWindow({
    super.key,
    required this.title,
    required this.artist,
    this.albumArt,
    required this.isPlaying,
    this.progress,
    this.windowState = const DesktopWindowState(),
    this.volume = 0.8,
    this.isMuted = false,
    this.accentColor,
    this.positionLabel,
    this.durationLabel,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    this.onSeek,
    this.onVolumeChanged,
    this.onToggleMute,
    this.onToggleAlwaysOnTop,
    this.onExpand,
    this.onClose,
  });

  @override
  State<MiniPlayerWindow> createState() => _MiniPlayerWindowState();
}

class _MiniPlayerWindowState extends State<MiniPlayerWindow> {
  bool _isHovered = false;
  bool _isProgressHovered = false;
  bool _showVolumeSlider = false;
  double? _dragProgress;
  late double _progress;
  late double _volume;
  late bool _isMuted;
  late bool _isAlwaysOnTop;

  @override
  void initState() {
    super.initState();
    _progress = (widget.progress ?? 0.0).clamp(0.0, 1.0);
    _volume = widget.volume.clamp(0.0, 1.0);
    _isMuted = widget.isMuted;
    _isAlwaysOnTop = widget.windowState.isAlwaysOnTop;
  }

  @override
  void didUpdateWidget(covariant MiniPlayerWindow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress && _dragProgress == null) {
      _progress = (widget.progress ?? 0.0).clamp(0.0, 1.0);
    }
    if (oldWidget.volume != widget.volume) {
      _volume = widget.volume.clamp(0.0, 1.0);
    }
    if (oldWidget.isMuted != widget.isMuted) {
      _isMuted = widget.isMuted;
    }
    if (oldWidget.windowState.isAlwaysOnTop !=
        widget.windowState.isAlwaysOnTop) {
      _isAlwaysOnTop = widget.windowState.isAlwaysOnTop;
    }
  }

  void _handleOptionalAction(String name, VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      debugPrint('MiniPlayerWindow: $name pressed (no handler attached)');
    }
  }

  void _toggleAlwaysOnTop() {
    setState(() => _isAlwaysOnTop = !_isAlwaysOnTop);
    _handleOptionalAction('toggleAlwaysOnTop', widget.onToggleAlwaysOnTop);
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _handleOptionalAction('toggleMute', widget.onToggleMute);
  }

  void _changeVolume(double value) {
    final next = value.clamp(0.0, 1.0);
    setState(() {
      _volume = next;
      if (next > 0 && _isMuted) _isMuted = false;
    });
    if (widget.onVolumeChanged != null) {
      widget.onVolumeChanged!(next);
    } else {
      debugPrint('MiniPlayerWindow: volume set to ${(next * 100).round()}%');
    }
  }

  void _commitSeek(double value) {
    final next = value.clamp(0.0, 1.0);
    setState(() {
      _progress = next;
      _dragProgress = null;
    });
    if (widget.onSeek != null) {
      widget.onSeek!(next);
    } else {
      debugPrint('MiniPlayerWindow: seek to ${(next * 100).round()}%');
    }
  }

  IconData get _volumeIcon {
    if (_isMuted || _volume <= 0.001) return Icons.volume_off_rounded;
    if (_volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? const Color(0xFF64D2FF);
    final opacity = widget.windowState.windowOpacity.clamp(0.2, 1.0);
    final effectiveProgress = _dragProgress ?? _progress;
    final hasProgress = widget.progress != null || widget.onSeek != null;
    final hasTimestamps = widget.positionLabel != null ||
        widget.durationLabel != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _showVolumeSlider = false;
      }),
      child: Opacity(
        opacity: opacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.42),
                blurRadius: 24.0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.0),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24.0, sigmaY: 24.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 340.0,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1F1F26).withValues(alpha: 0.84),
                      const Color(0xFF121216).withValues(alpha: 0.88),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: _isHovered ? 0.24 : 0.12,
                    ),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12.0, 12.0, 10.0, 8.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _AlbumArtFrame(
                                albumArt: widget.albumArt,
                                accentColor: accent,
                                isPlaying: widget.isPlaying,
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      widget.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.68),
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    if (hasTimestamps) ...[
                                      const SizedBox(height: 3.0),
                                      Text(
                                        '${widget.positionLabel ?? '0:00'} / ${widget.durationLabel ?? '--:--'}',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.48),
                                          fontSize: 10.5,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              AnimatedOpacity(
                                opacity: (_isHovered || _isAlwaysOnTop)
                                    ? 1.0
                                    : 0.0,
                                duration: const Duration(milliseconds: 150),
                                child: IgnorePointer(
                                  ignoring: !(_isHovered || _isAlwaysOnTop),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _WindowChromeButton(
                                        icon: _isAlwaysOnTop
                                            ? Icons.push_pin_rounded
                                            : Icons.push_pin_outlined,
                                        tooltip: _isAlwaysOnTop
                                            ? 'Unpin from top'
                                            : 'Pin on top',
                                        color: _isAlwaysOnTop
                                            ? accent
                                            : Colors.white70,
                                        onPressed: _toggleAlwaysOnTop,
                                      ),
                                      if (_isHovered) ...[
                                        _WindowChromeButton(
                                          icon: Icons.open_in_full_rounded,
                                          tooltip: 'Expand to main window',
                                          onPressed: () =>
                                              _handleOptionalAction(
                                            'expand',
                                            widget.onExpand,
                                          ),
                                        ),
                                        _WindowChromeButton(
                                          icon: Icons.close_rounded,
                                          tooltip: 'Close mini player',
                                          hoverColor: const Color(0xFFFF5E5E),
                                          onPressed: () =>
                                              _handleOptionalAction(
                                            'close',
                                            widget.onClose,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10.0),
                          Row(
                            children: [
                              const SizedBox(width: 4.0),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: _showVolumeSlider
                                      ? MainAxisAlignment.start
                                      : MainAxisAlignment.center,
                                  children: [
                                    _TransportButton(
                                      icon: Icons.skip_previous_rounded,
                                      tooltip: 'Previous',
                                      size: 20.0,
                                      onPressed: widget.onPrevious,
                                    ),
                                    const SizedBox(width: 8.0),
                                    Tooltip(
                                      message:
                                          widget.isPlaying ? 'Pause' : 'Play',
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: widget.onPlayPause,
                                          customBorder: const CircleBorder(),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 160,
                                            ),
                                            width: 36.0,
                                            height: 36.0,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: widget.isPlaying
                                                    ? [
                                                        accent.withValues(
                                                          alpha: 0.92,
                                                        ),
                                                        Color.lerp(
                                                              accent,
                                                              Colors.white,
                                                              0.22,
                                                            ) ??
                                                            accent,
                                                      ]
                                                    : [
                                                        Colors.white.withValues(
                                                          alpha: 0.20,
                                                        ),
                                                        Colors.white.withValues(
                                                          alpha: 0.12,
                                                        ),
                                                      ],
                                              ),
                                              border: Border.all(
                                                color: Colors.white.withValues(
                                                  alpha: widget.isPlaying
                                                      ? 0.35
                                                      : 0.18,
                                                ),
                                                width: 0.8,
                                              ),
                                            ),
                                            child: Icon(
                                              widget.isPlaying
                                                  ? Icons.pause_rounded
                                                  : Icons.play_arrow_rounded,
                                              color: widget.isPlaying
                                                  ? const Color(0xFF0A0A0D)
                                                  : Colors.white,
                                              size: 22.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    _TransportButton(
                                      icon: Icons.skip_next_rounded,
                                      tooltip: 'Next',
                                      size: 20.0,
                                      onPressed: widget.onNext,
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                padding: EdgeInsets.symmetric(
                                  horizontal: _showVolumeSlider ? 6.0 : 0.0,
                                  vertical: 2.0,
                                ),
                                decoration: BoxDecoration(
                                  color: _showVolumeSlider
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_showVolumeSlider)
                                      SizedBox(
                                        width: 66.0,
                                        height: 24.0,
                                        child: SliderTheme(
                                          data: SliderThemeData(
                                            trackHeight: 2.5,
                                            activeTrackColor: accent,
                                            inactiveTrackColor: Colors.white
                                                .withValues(alpha: 0.20),
                                            thumbColor: Colors.white,
                                            thumbShape:
                                                const RoundSliderThumbShape(
                                              enabledThumbRadius: 4.5,
                                            ),
                                            overlayShape:
                                                const RoundSliderOverlayShape(
                                              overlayRadius: 9.0,
                                            ),
                                            overlayColor: accent.withValues(
                                              alpha: 0.22,
                                            ),
                                          ),
                                          child: Slider(
                                            value: _isMuted ? 0.0 : _volume,
                                            onChanged: _changeVolume,
                                          ),
                                        ),
                                      ),
                                    MouseRegion(
                                      onEnter: (_) => setState(
                                        () => _showVolumeSlider = true,
                                      ),
                                      child: _WindowChromeButton(
                                        icon: _volumeIcon,
                                        tooltip: _isMuted
                                            ? 'Unmute'
                                            : 'Mute (${(_volume * 100).round()}%)',
                                        color: _isMuted
                                            ? const Color(0xFFFF8A80)
                                            : Colors.white70,
                                        onPressed: _toggleMute,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (hasProgress)
                      _InteractiveProgressBar(
                        value: effectiveProgress,
                        accentColor: accent,
                        isActive: _isProgressHovered || _dragProgress != null,
                        onHoverChanged: (hover) =>
                            setState(() => _isProgressHovered = hover),
                        onChanged: (value) =>
                            setState(() => _dragProgress = value),
                        onChangeEnd: _commitSeek,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlbumArtFrame extends StatelessWidget {
  final Widget? albumArt;
  final Color accentColor;
  final bool isPlaying;

  const _AlbumArtFrame({
    required this.albumArt,
    required this.accentColor,
    required this.isPlaying,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.0,
      height: 50.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11.0),
        border: Border.all(
          color: Colors.white.withValues(alpha: isPlaying ? 0.22 : 0.12),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: (isPlaying ? accentColor : Colors.black)
                .withValues(alpha: isPlaying ? 0.24 : 0.32),
            blurRadius: 10.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.0),
        child: albumArt ?? _VinylGradientFallback(accentColor: accentColor),
      ),
    );
  }
}

class _VinylGradientFallback extends StatelessWidget {
  final Color accentColor;

  const _VinylGradientFallback({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.2, -0.25),
          radius: 1.1,
          colors: [
            const Color(0xFF34343E),
            const Color(0xFF17171D),
            const Color(0xFF0A0A0E),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _VinylGroovePainter(accentColor: accentColor),
        child: Center(
          child: Container(
            width: 20.0,
            height: 20.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withValues(alpha: 0.92),
                  const Color(0xFF3A3070),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.35),
                  blurRadius: 6.0,
                ),
              ],
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: Colors.white,
              size: 12.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _VinylGroovePainter extends CustomPainter {
  final Color accentColor;

  const _VinylGroovePainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final groovePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = Colors.white.withValues(alpha: 0.08);

    for (final factor in [0.30, 0.38, 0.46]) {
      canvas.drawCircle(center, size.shortestSide * factor, groovePaint);
    }

    final sheenPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = accentColor.withValues(alpha: 0.18);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.shortestSide * 0.36),
      -1.2,
      0.9,
      false,
      sheenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VinylGroovePainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}

class _InteractiveProgressBar extends StatelessWidget {
  final double value;
  final Color accentColor;
  final bool isActive;
  final ValueChanged<bool> onHoverChanged;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  const _InteractiveProgressBar({
    required this.value,
    required this.accentColor,
    required this.isActive,
    required this.onHoverChanged,
    required this.onChanged,
    required this.onChangeEnd,
  });

  double _ratioForOffset(double dx, double width) {
    if (width <= 0) return 0.0;
    return (dx / width).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final clamped = value.clamp(0.0, 1.0);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) =>
                onChangeEnd(_ratioForOffset(details.localPosition.dx, width)),
            onHorizontalDragStart: (details) =>
                onChanged(_ratioForOffset(details.localPosition.dx, width)),
            onHorizontalDragUpdate: (details) =>
                onChanged(_ratioForOffset(details.localPosition.dx, width)),
            onHorizontalDragEnd: (_) => onChangeEnd(clamped),
            child: SizedBox(
              height: 10.0,
              width: double.infinity,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: isActive ? 4.5 : 2.5,
                      width: width,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 60),
                      height: isActive ? 4.5 : 2.5,
                      width: width * clamped,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            accentColor.withValues(alpha: 0.85),
                            accentColor,
                          ],
                        ),
                      ),
                    ),
                    if (isActive)
                      Positioned(
                        left: (width * clamped - 5.0).clamp(0.0, width - 10.0),
                        child: Container(
                          width: 10.0,
                          height: 10.0,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.65),
                                blurRadius: 6.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TransportButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onPressed;

  const _TransportButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onPressed,
  });

  @override
  State<_TransportButton> createState() => _TransportButtonState();
}

class _TransportButtonState extends State<_TransportButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: _hovered
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.icon,
                color: _hovered
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.88),
                size: widget.size,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowChromeButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color? hoverColor;
  final VoidCallback onPressed;

  const _WindowChromeButton({
    required this.icon,
    required this.tooltip,
    this.color = Colors.white70,
    this.hoverColor,
    required this.onPressed,
  });

  @override
  State<_WindowChromeButton> createState() => _WindowChromeButtonState();
}

class _WindowChromeButtonState extends State<_WindowChromeButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        _hovered ? (widget.hoverColor ?? Colors.white) : widget.color;
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(999.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.all(4.5),
              decoration: BoxDecoration(
                color: _hovered
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, size: 15.5, color: activeColor),
            ),
          ),
        ),
      ),
    );
  }
}
