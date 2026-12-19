import 'package:flutter/material.dart';

enum StageThemePreset {
  aurora,
  neonCyber,
  midnightVinyl,
  sakuraDream,
  sunsetGlow,
  deepOcean,
  emeraldForest,
  minimalMonochrome,
}

class StageConfig {
  final int particleCount;
  final bool enable3DParticles;
  final double spectrumSensitivity;
  final List<Color> particleColors;
  final List<Color> backgroundGradient;
  final Color activeLyricColor;
  final Color inactiveLyricColor;

  const StageConfig({
    this.particleCount = 60,
    this.enable3DParticles = true,
    this.spectrumSensitivity = 1.5,
    this.particleColors = const [
      Color(0xFF818CF8),
      Color(0xFFC084FC),
      Color(0xFFF472B6),
    ],
    this.backgroundGradient = const [
      Color(0xFF0F172A),
      Color(0xFF1E1B4B),
    ],
    this.activeLyricColor = const Color(0xFFFFFFFF),
    this.inactiveLyricColor = const Color(0x66FFFFFF),
  });

  factory StageConfig.fromPreset(StageThemePreset preset) {
    switch (preset) {
      case StageThemePreset.aurora:
        return const StageConfig(
          particleColors: [
            Color(0xFF818CF8),
            Color(0xFFC084FC),
            Color(0xFFF472B6),
          ],
          backgroundGradient: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
          activeLyricColor: Color(0xFFFFFFFF),
          inactiveLyricColor: Color(0x66FFFFFF),
        );
      case StageThemePreset.neonCyber:
        return const StageConfig(
          particleCount: 80,
          spectrumSensitivity: 2.0,
          particleColors: [
            Color(0xFF00F5D4),
            Color(0xFF00BBF9),
            Color(0xFFF15BB5),
          ],
          backgroundGradient: [Color(0xFF090A1A), Color(0xFF1A0B2E)],
          activeLyricColor: Color(0xFF00F5D4),
          inactiveLyricColor: Color(0x55E2E8F0),
        );
      case StageThemePreset.midnightVinyl:
        return const StageConfig(
          particleCount: 40,
          spectrumSensitivity: 1.1,
          particleColors: [
            Color(0xFFD97706),
            Color(0xFFF59E0B),
            Color(0xFFFDE68A),
          ],
          backgroundGradient: [Color(0xFF111111), Color(0xFF271C15)],
          activeLyricColor: Color(0xFFFDE68A),
          inactiveLyricColor: Color(0x55FDE68A),
        );
      case StageThemePreset.sakuraDream:
        return const StageConfig(
          particleCount: 55,
          particleColors: [
            Color(0xFFF9A8D4),
            Color(0xFFF472B6),
            Color(0xFFFDA4AF),
          ],
          backgroundGradient: [Color(0xFF2D142C), Color(0xFF510A32)],
          activeLyricColor: Color(0xFFFFF1F2),
          inactiveLyricColor: Color(0x66FECDD3),
        );
      case StageThemePreset.sunsetGlow:
        return const StageConfig(
          particleColors: [
            Color(0xFFFB923C),
            Color(0xFFF43F5E),
            Color(0xFFFACC15),
          ],
          backgroundGradient: [Color(0xFF2A0F18), Color(0xFF4C1D24)],
          activeLyricColor: Color(0xFFFFEDD5),
          inactiveLyricColor: Color(0x66FED7AA),
        );
      case StageThemePreset.deepOcean:
        return const StageConfig(
          particleColors: [
            Color(0xFF38BDF8),
            Color(0xFF0EA5E9),
            Color(0xFF2DD4BF),
          ],
          backgroundGradient: [Color(0xFF082F49), Color(0xFF0F172A)],
          activeLyricColor: Color(0xFFE0F2FE),
          inactiveLyricColor: Color(0x66BAE6FD),
        );
      case StageThemePreset.emeraldForest:
        return const StageConfig(
          particleColors: [
            Color(0xFF34D399),
            Color(0xFF10B981),
            Color(0xFFA7F3D0),
          ],
          backgroundGradient: [Color(0xFF062C22), Color(0xFF0F241E)],
          activeLyricColor: Color(0xFFECFDF5),
          inactiveLyricColor: Color(0x66A7F3D0),
        );
      case StageThemePreset.minimalMonochrome:
        return const StageConfig(
          particleCount: 25,
          spectrumSensitivity: 0.9,
          particleColors: [
            Color(0xFFE5E7EB),
            Color(0xFF9CA3AF),
            Color(0xFFFFFFFF),
          ],
          backgroundGradient: [Color(0xFF0A0A0A), Color(0xFF171717)],
          activeLyricColor: Color(0xFFFFFFFF),
          inactiveLyricColor: Color(0x55FFFFFF),
        );
    }
  }
}
