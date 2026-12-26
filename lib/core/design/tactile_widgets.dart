import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pyro_music/core/design/tactile_haptics.dart';

/// Restrained warm material tokens inspired by 2027 tactile design:
/// - Washi paper light base (`#F6F2E9`)
/// - Warm obsidian dark base (`#151412`)
/// - Single top light direction & subtle rim highlights
class TactilePalette {
  const TactilePalette._();

  static const Color washiLight = Color(0xFFF6F2E9);
  static const Color washiCardLight = Color(0xFFFDFBF6);
  static const Color washiInkLight = Color(0xFF1F1D1A);
  static const Color washiMutedLight = Color(0xFF6B655B);

  static const Color obsidianDark = Color(0xFF151412);
  static const Color obsidianCardDark = Color(0xFF1E1C19);
  static const Color obsidianInkDark = Color(0xFFF3EFE6);
  static const Color obsidianMutedDark = Color(0xFFA29B8E);

  static const Color vermilion = Color(0xFFC84B31);
  static const Color celadon = Color(0xFF4F7A70);
  static const Color brass = Color(0xFFB58A44);

  static Color paper(Brightness brightness) =>
      brightness == Brightness.dark ? obsidianDark : washiLight;

  static Color card(Brightness brightness) =>
      brightness == Brightness.dark ? obsidianCardDark : washiCardLight;

  static Color ink(Brightness brightness) =>
      brightness == Brightness.dark ? obsidianInkDark : washiInkLight;

  static Color muted(Brightness brightness) =>
      brightness == Brightness.dark ? obsidianMutedDark : washiMutedLight;
}

/// Subtle procedural washi-paper fiber & grain overlay.
/// Uses very low alpha in dark mode so grain never reads as compression noise.
class WashiPaperBackground extends StatelessWidget {
  const WashiPaperBackground({
    super.key,
    required this.child,
    this.tintColor,
    this.borderRadius = BorderRadius.zero,
    this.grainOpacity,
  });

  final Widget child;
  final Color? tintColor;
  final BorderRadius borderRadius;
  final double? grainOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = tintColor ??
        (isDark ? TactilePalette.obsidianCardDark : TactilePalette.washiCardLight);
    final opacity = grainOpacity ?? (isDark ? 0.022 : 0.045);

    return ClipRRect(
      borderRadius: borderRadius,
      child: CustomPaint(
        painter: _WashiGrainPainter(
          baseColor: baseColor,
          grainOpacity: opacity,
          isDark: isDark,
        ),
        child: child,
      ),
    );
  }
}

class _WashiGrainPainter extends CustomPainter {
  const _WashiGrainPainter({
    required this.baseColor,
    required this.grainOpacity,
    required this.isDark,
  });

  final Color baseColor;
  final double grainOpacity;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = baseColor);

    final rand = math.Random(2027);
    final grainPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF4A4235))
          .withValues(alpha: grainOpacity);

    // Light deterministic speckles
    final dotCount = ((size.width * size.height) / 900).clamp(80, 700).toInt();
    for (var i = 0; i < dotCount; i++) {
      final dx = rand.nextDouble() * size.width;
      final dy = rand.nextDouble() * size.height;
      final r = 0.45 + rand.nextDouble() * 0.75;
      canvas.drawCircle(Offset(dx, dy), r, grainPaint);
    }

    // Subtle horizontal washi fibers
    final fiberPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF5A5144))
          .withValues(alpha: grainOpacity * 0.7)
      ..strokeWidth = 0.6;
    final fiberCount = (size.height / 24).clamp(6, 36).toInt();
    for (var i = 0; i < fiberCount; i++) {
      final y = rand.nextDouble() * size.height;
      final x1 = rand.nextDouble() * size.width;
      final len = 14 + rand.nextDouble() * 34;
      canvas.drawLine(Offset(x1, y), Offset(x1 + len, y + (rand.nextDouble() - 0.5) * 2), fiberPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WashiGrainPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor ||
        oldDelegate.grainOpacity != grainOpacity ||
        oldDelegate.isDark != isDark;
  }
}

/// Micro-skeuomorphic tactile surface with single top-down light source,
/// crisp 1px rim highlight, and damped spring press feedback.
class TactilePressSurface extends StatefulWidget {
  const TactilePressSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
    this.pressedScale = 0.975,
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double pressedScale;
  final bool enableHaptics;

  @override
  State<TactilePressSurface> createState() => _TactilePressSurfaceState();
}

class _TactilePressSurfaceState extends State<TactilePressSurface> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (value && widget.enableHaptics) {
      TactileHaptics.detent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = widget.backgroundColor ??
        (isDark ? TactilePalette.obsidianCardDark : TactilePalette.washiCardLight);

    // 2027 dark-mode safe rim highlight rules:
    // Top edge carries depth on dark surfaces instead of heavy drop shadows.
    final topEdgeColor = isDark
        ? Colors.white.withValues(alpha: _pressed ? 0.05 : 0.13)
        : Colors.white.withValues(alpha: _pressed ? 0.55 : 0.92);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xFF2B251D).withValues(alpha: 0.09);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptics) TactileHaptics.press();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 85 : 220),
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: widget.borderRadius,
            border: Border.all(color: borderColor, width: 1),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: _pressed ? 0.18 : 0.38),
                      blurRadius: _pressed ? 6 : 16,
                      offset: Offset(0, _pressed ? 2 : 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFF2A241B)
                          .withValues(alpha: _pressed ? 0.05 : 0.08),
                      blurRadius: _pressed ? 4 : 14,
                      offset: Offset(0, _pressed ? 1 : 5),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.75),
                      blurRadius: 0,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            border: Border(
              top: BorderSide(color: topEdgeColor, width: 1),
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Mechanical odometer-style rolling digit counter with tabular figures.
class RollingDigitsText extends StatelessWidget {
  const RollingDigitsText({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 620),
    this.fractionDigits = 0,
  });

  final double value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.titleLarge)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutExpo,
      builder: (context, animatedValue, _) {
        final formatted = fractionDigits > 0
            ? animatedValue.toStringAsFixed(fractionDigits)
            : _formatWithCommas(animatedValue.round());
        return Text(
          '$prefix$formatted$suffix',
          style: effectiveStyle,
        );
      },
    );
  }

  static String _formatWithCommas(int number) {
    final str = number.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buffer.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return number < 0 ? '-$buffer' : buffer.toString();
  }
}
