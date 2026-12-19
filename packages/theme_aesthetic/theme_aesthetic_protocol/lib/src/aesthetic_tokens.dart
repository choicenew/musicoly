import 'package:flutter/material.dart';
import 'aesthetic_preset.dart';

/// Design Tokens governing UI styling across all aesthetic presets.
class AestheticTokens {
  final AestheticPreset preset;
  final Color primaryColor;
  final Color secondaryColor;
  final Color surfaceColor;
  final Color backgroundColor;
  final List<Color> backgroundGradientColors;
  final Color lyricAccentColor;
  final double glassBlurSigma;
  final double glassOpacity;
  final double cardRadius;
  final bool isOledDark;
  final bool enableJuicySpring;

  const AestheticTokens({
    required this.preset,
    required this.primaryColor,
    Color? secondaryColor,
    required this.surfaceColor,
    required this.backgroundColor,
    List<Color>? backgroundGradientColors,
    Color? lyricAccentColor,
    this.glassBlurSigma = 20.0,
    this.glassOpacity = 0.25,
    this.cardRadius = 16.0,
    this.isOledDark = false,
    this.enableJuicySpring = true,
  })  : secondaryColor = secondaryColor ?? primaryColor,
        backgroundGradientColors =
            backgroundGradientColors ?? const [Color(0xFF0F172A), Color(0xFF090D16)],
        lyricAccentColor = lyricAccentColor ?? primaryColor;

  factory AestheticTokens.forPreset(AestheticPreset preset, {Color? primaryColor}) {
    final primary = primaryColor ?? const Color(0xFF6366F1);
    switch (preset) {
      case AestheticPreset.macOSGlass:
        return AestheticTokens(
          preset: preset,
          primaryColor: primary,
          surfaceColor: Colors.white.withValues(alpha: 0.15),
          backgroundColor: const Color(0xFF0F172A),
          glassBlurSigma: 25.0,
          glassOpacity: 0.20,
          cardRadius: 18.0,
          isOledDark: false,
          enableJuicySpring: true,
        );
      case AestheticPreset.minimalWeb:
        return AestheticTokens(
          preset: preset,
          primaryColor: primary,
          surfaceColor: const Color(0xFF1E293B),
          backgroundColor: const Color(0xFF090D16),
          glassBlurSigma: 10.0,
          glassOpacity: 0.40,
          cardRadius: 12.0,
          isOledDark: false,
          enableJuicySpring: false,
        );
      case AestheticPreset.darkOLED:
        return AestheticTokens(
          preset: preset,
          primaryColor: primary,
          surfaceColor: const Color(0xFF121212),
          backgroundColor: Colors.black,
          glassBlurSigma: 0.0,
          glassOpacity: 0.0,
          cardRadius: 8.0,
          isOledDark: true,
          enableJuicySpring: false,
        );
      case AestheticPreset.material3Dynamic:
        return AestheticTokens(
          preset: preset,
          primaryColor: primary,
          surfaceColor: primary.withValues(alpha: 0.12),
          backgroundColor: const Color(0xFF141218),
          glassBlurSigma: 15.0,
          glassOpacity: 0.30,
          cardRadius: 24.0,
          isOledDark: false,
          enableJuicySpring: true,
        );
      case AestheticPreset.juicyPhysics:
        return AestheticTokens(
          preset: preset,
          primaryColor: primary,
          surfaceColor: const Color(0xFF1E1B4B),
          backgroundColor: const Color(0xFF0F0E26),
          glassBlurSigma: 18.0,
          glassOpacity: 0.35,
          cardRadius: 20.0,
          isOledDark: false,
          enableJuicySpring: true,
        );
    }
  }
}
