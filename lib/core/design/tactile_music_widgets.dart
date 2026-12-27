import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:pyro_music/core/design/tactile_haptics.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';

/// 3D translucent acrylic CD jewel case with a holographic rainbow disc
/// peeking out the right side (inspired by @uishamim68's iOS Music UI).
class AcrylicCdCase extends StatefulWidget {
  const AcrylicCdCase({
    super.key,
    this.size = 220,
    this.accentColor = TactilePalette.vermilion,
    this.artwork,
    this.isPlaying = false,
    this.labelText,
  });

  final double size;
  final Color accentColor;
  final Widget? artwork;
  final bool isPlaying;
  final String? labelText;

  @override
  State<AcrylicCdCase> createState() => _AcrylicCdCaseState();
}

class _AcrylicCdCaseState extends State<AcrylicCdCase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.isPlaying) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AcrylicCdCase oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!widget.isPlaying && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final discSize = s * 0.86;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: s * 1.24,
      height: s,
      child: Stack(
        alignment: Alignment.centerLeft,
        clipBehavior: Clip.none,
        children: [
          // Soft ambient floor shadow
          Positioned(
            left: s * 0.06,
            right: s * 0.06,
            bottom: -10,
            child: Container(
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withValues(alpha: isDark ? 0.25 : 0.18),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),

          // Holographic rainbow CD peeking out the right
          Positioned(
            right: 0,
            child: AnimatedBuilder(
              animation: _spinController,
              builder: (_, child) => Transform.rotate(
                angle: _spinController.value * math.pi * 2,
                child: child,
              ),
              child: CustomPaint(
                size: Size.square(discSize),
                painter: _HolographicDiscPainter(accent: widget.accentColor),
              ),
            ),
          ),

          // Translucent acrylic jewel case with left hinge
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.accentColor.withValues(alpha: isDark ? 0.34 : 0.28),
                  widget.accentColor.withValues(alpha: isDark ? 0.16 : 0.12),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.65),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Album artwork or minimalist arch graphic
                  if (widget.artwork != null)
                    widget.artwork!
                  else
                    CustomPaint(
                      painter: _BookletArchPainter(
                        accent: widget.accentColor,
                        isDark: isDark,
                      ),
                    ),

                  // Top-left specular plastic sheen
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white.withValues(alpha: isDark ? 0.14 : 0.36),
                          Colors.transparent,
                          Colors.white.withValues(alpha: isDark ? 0.04 : 0.12),
                        ],
                        stops: const [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),

                  // Left acrylic hinge ridge
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: isDark ? 0.18 : 0.48),
                            Colors.black.withValues(alpha: isDark ? 0.24 : 0.08),
                            Colors.white.withValues(alpha: isDark ? 0.08 : 0.24),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (widget.labelText != null && widget.labelText!.isNotEmpty)
                    Positioned(
                      left: 24,
                      bottom: 14,
                      right: 14,
                      child: Text(
                        widget.labelText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: Colors.white.withValues(alpha: 0.92),
                          shadows: const [
                            Shadow(color: Colors.black38, blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HolographicDiscPainter extends CustomPainter {
  const _HolographicDiscPainter({required this.accent});
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Metallic silver base
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFE9EBF0), Color(0xFFD1D6E0), Color(0xFFBCC3D0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Iridescent rainbow diffraction sweep
    canvas.drawCircle(
      center,
      radius * 0.96,
      Paint()
        ..shader = SweepGradient(
          colors: [
            Colors.cyanAccent.withValues(alpha: 0.45),
            Colors.pinkAccent.withValues(alpha: 0.40),
            Colors.amberAccent.withValues(alpha: 0.42),
            Colors.lightGreenAccent.withValues(alpha: 0.36),
            Colors.blueAccent.withValues(alpha: 0.42),
            Colors.cyanAccent.withValues(alpha: 0.45),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Subtle concentric optical tracks
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.35);
    for (double r = radius * 0.35; r < radius * 0.94; r += 6) {
      canvas.drawCircle(center, r, groove);
    }

    // Inner ring & accent hub
    canvas.drawCircle(center, radius * 0.28, Paint()..color = Colors.white.withValues(alpha: 0.8));
    canvas.drawCircle(center, radius * 0.22, Paint()..color = accent.withValues(alpha: 0.85));
    canvas.drawCircle(center, radius * 0.09, Paint()..color = const Color(0xFFF4F4F6));
  }

  @override
  bool shouldRepaint(covariant _HolographicDiscPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _BookletArchPainter extends CustomPainter {
  const _BookletArchPainter({required this.accent, required this.isDark});
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: isDark ? 0.55 : 0.72),
          accent.withValues(alpha: isDark ? 0.22 : 0.34),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: 0.35);
    final center = Offset(size.width * 0.56, size.height * 0.55);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, size.width * 0.14 * i, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BookletArchPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.isDark != isDark;
}

/// Interactive vertical-bar waveform progress scrubber.
class WaveformProgressBar extends StatelessWidget {
  const WaveformProgressBar({
    super.key,
    required this.progress,
    this.activeColor = TactilePalette.vermilion,
    this.inactiveColor,
    this.barCount = 38,
    this.height = 38,
    this.onSeek,
  });

  /// Progress in `0.0..1.0`.
  final double progress;
  final Color activeColor;
  final Color? inactiveColor;
  final int barCount;
  final double height;
  final ValueChanged<double>? onSeek;

  static double _barAmplitude(int index, int total) {
    final t = index / total;
    final wave = 0.42 +
        0.34 * math.sin(t * math.pi * 5.2 + 0.6) +
        0.24 * math.cos(t * math.pi * 11.4);
    return wave.clamp(0.22, 1.0);
  }

  void _handleTouch(Offset localPosition, double width) {
    if (onSeek == null || width <= 0) return;
    final next = (localPosition.dx / width).clamp(0.0, 1.0);
    TactileHaptics.tick();
    onSeek!(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = progress.clamp(0.0, 1.0);
    final muted = inactiveColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.14));

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _handleTouch(d.localPosition, width),
          onHorizontalDragUpdate: (d) => _handleTouch(d.localPosition, width),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(barCount, (i) {
                final ratio = i / (barCount - 1);
                final isPlayed = ratio <= clamped;
                final barH = height * _barAmplitude(i, barCount);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: math.max(2.2, (width / barCount) * 0.48),
                  height: barH,
                  decoration: BoxDecoration(
                    color: isPlayed ? activeColor : muted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

/// Frosted glass capsule mini-player dock inspired by @uishamim68.
class FloatingGlassMiniPlayer extends StatelessWidget {
  const FloatingGlassMiniPlayer({
    super.key,
    required this.title,
    required this.subtitle,
    this.isPlaying = false,
    this.accentColor = TactilePalette.vermilion,
    this.onTap,
    this.onTogglePlay,
    this.onNext,
  });

  final String title;
  final String subtitle;
  final bool isPlaying;
  final Color accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePlay;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = TactilePalette.ink(Theme.of(context).brightness);
    final muted = TactilePalette.muted(Theme.of(context).brightness);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? TactilePalette.obsidianCardDark.withValues(alpha: 0.78)
                    : Colors.white.withValues(alpha: 0.80),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.75),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: CustomPaint(
                      painter: _HolographicDiscPainter(accent: accentColor),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      TactileHaptics.press();
                      onTogglePlay?.call();
                    },
                    icon: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: ink,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      TactileHaptics.detent();
                      onNext?.call();
                    },
                    icon: Icon(Icons.skip_next_rounded, color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile rotary knob with recessed dial ticks (for EQ / Volume Boost / Speed).
class TactileRotaryKnob extends StatelessWidget {
  const TactileRotaryKnob({
    super.key,
    required this.value,
    required this.label,
    this.size = 112,
    this.accentColor = TactilePalette.vermilion,
    this.onChanged,
  });

  /// Normalized value in `0.0..1.0`.
  final double value;
  final String label;
  final double size;
  final Color accentColor;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = value.clamp(0.0, 1.0);
    final displayVal = (clamped * 100).round();

    return GestureDetector(
      onPanUpdate: (details) {
        if (onChanged == null) return;
        final next = (clamped - details.delta.dy * 0.008).clamp(0.0, 1.0);
        if ((next * 100).round() != displayVal) {
          TactileHaptics.tick();
        }
        onChanged!(next);
      },
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RotaryKnobPainter(
            value: clamped,
            accent: accentColor,
            isDark: isDark,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$displayVal',
                  style: TextStyle(
                    fontSize: size * 0.22,
                    fontWeight: FontWeight.w800,
                    color: TactilePalette.ink(Theme.of(context).brightness),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: size * 0.095,
                    fontWeight: FontWeight.w600,
                    color: TactilePalette.muted(Theme.of(context).brightness),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RotaryKnobPainter extends CustomPainter {
  const _RotaryKnobPainter({
    required this.value,
    required this.accent,
    required this.isDark,
  });

  final double value;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    const totalTicks = 24;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    for (var i = 0; i <= totalTicks; i++) {
      final t = i / totalTicks;
      final angle = startAngle + sweepAngle * t;
      final isActive = t <= value;
      final p1 = Offset(center.dx + math.cos(angle) * (r * 0.78), center.dy + math.sin(angle) * (r * 0.78));
      final p2 = Offset(center.dx + math.cos(angle) * (r * 0.94), center.dy + math.sin(angle) * (r * 0.94));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = isActive ? 2.4 : 1.5
          ..strokeCap = StrokeCap.round
          ..color = isActive
              ? accent
              : (isDark ? Colors.white24 : Colors.black12),
      );
    }

    // Raised inner dial face
    canvas.drawCircle(
      center + const Offset(0, 3),
      r * 0.64,
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.45 : 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      center,
      r * 0.64,
      Paint()
        ..color = isDark ? TactilePalette.obsidianCardDark : TactilePalette.washiCardLight,
    );
    canvas.drawCircle(
      center,
      r * 0.64,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
    );
  }

  @override
  bool shouldRepaint(covariant _RotaryKnobPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.accent != accent || oldDelegate.isDark != isDark;
}
