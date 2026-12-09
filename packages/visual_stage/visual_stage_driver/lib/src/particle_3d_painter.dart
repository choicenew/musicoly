import 'dart:math';
import 'package:flutter/material.dart';
import 'package:visual_stage_protocol/visual_stage_protocol.dart';

/// CustomPainter rendering 3D kinetic light particles responding to audio beats (inspired by folia-major).
class Particle3DPainter extends CustomPainter {
  final double animationValue;
  final StageConfig config;
  final Random _random = Random(42);

  Particle3DPainter({
    required this.animationValue,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.45;

    for (int i = 0; i < config.particleCount; i++) {
      final angle = (i / config.particleCount) * 2 * pi + (animationValue * 2 * pi);
      final radiusOffset = sin(animationValue * pi * 2 + i) * 20;
      final currentRadius = maxRadius + radiusOffset;

      final x = center.dx + currentRadius * cos(angle);
      final y = center.dy + currentRadius * sin(angle);

      final colorIndex = i % config.particleColors.length;
      final paint = Paint()
        ..color = config.particleColors[colorIndex].withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawCircle(Offset(x, y), 6.0 + (i % 4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant Particle3DPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
