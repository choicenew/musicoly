import 'package:flutter/material.dart';
import 'package:visual_stage_driver/visual_stage_driver.dart';
import 'package:visual_stage_protocol/visual_stage_protocol.dart';

/// Fullscreen 3D Stage Canvas Widget inspired by folia-major.
class Stage3DLyricCanvas extends StatefulWidget {
  final Widget child;
  final StageConfig config;

  const Stage3DLyricCanvas({
    super.key,
    required this.child,
    this.config = const StageConfig(),
  });

  @override
  State<Stage3DLyricCanvas> createState() => _Stage3DLyricCanvasState();
}

class _Stage3DLyricCanvasState extends State<Stage3DLyricCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: Particle3DPainter(
            animationValue: _controller.value,
            config: widget.config,
          ),
          child: widget.child,
        );
      },
    );
  }
}
