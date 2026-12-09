import 'package:flutter/material.dart';

class StageConfig {
  final int particleCount;
  final bool enable3DParticles;
  final double spectrumSensitivity;
  final List<Color> particleColors;

  const StageConfig({
    this.particleCount = 60,
    this.enable3DParticles = true,
    this.spectrumSensitivity = 1.5,
    this.particleColors = const [
      Color(0xFF818CF8),
      Color(0xFFC084FC),
      Color(0xFFF472B6),
    ],
  });
}
