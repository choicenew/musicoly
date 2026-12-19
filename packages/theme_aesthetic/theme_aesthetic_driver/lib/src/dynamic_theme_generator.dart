import 'package:flutter/material.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';
import 'palette_extractor.dart';

/// Folia / Feishin-style Dynamic Theme Generator.
///
/// Generates harmonious primary, secondary, surface, background gradient,
/// and lyric accent colors from a [MoodType], a seed [Color], or album art.
class DynamicThemeGenerator {
  static const Map<MoodType, Color> _moodSeedColors = {
    MoodType.chill: Color(0xFF38BDF8),
    MoodType.energetic: Color(0xFFF43F5E),
    MoodType.melancholy: Color(0xFF6366F1),
    MoodType.focus: Color(0xFF10B981),
    MoodType.warm: Color(0xFFF59E0B),
    MoodType.midnight: Color(0xFF8B5CF6),
    MoodType.vibrant: Color(0xFFEC4899),
  };

  /// Generates [AestheticTokens] from a [Color] seed.
  static AestheticTokens fromSeedColor(
    Color seedColor, {
    AestheticPreset preset = AestheticPreset.material3Dynamic,
  }) {
    final hsl = HSLColor.fromColor(seedColor);

    final primary = hsl
        .withSaturation((hsl.saturation * 1.05).clamp(0.45, 0.92))
        .withLightness(hsl.lightness.clamp(0.48, 0.65))
        .toColor();

    // Analogous shift (+36 deg) for secondary accent
    final secondary = hsl
        .withHue((hsl.hue + 36.0) % 360.0)
        .withSaturation((hsl.saturation * 0.9).clamp(0.35, 0.85))
        .withLightness(hsl.lightness.clamp(0.50, 0.68))
        .toColor();

    // High-contrast, luminous lyric accent
    final lyricAccent = hsl
        .withHue((hsl.hue + 18.0) % 360.0)
        .withSaturation((hsl.saturation * 1.1).clamp(0.65, 1.0))
        .withLightness(0.74)
        .toColor();

    final isOled = preset == AestheticPreset.darkOLED;

    final background = isOled
        ? Colors.black
        : hsl
            .withSaturation((hsl.saturation * 0.45).clamp(0.15, 0.40))
            .withLightness(0.07)
            .toColor();

    final surface = isOled
        ? const Color(0xFF121212)
        : hsl
            .withSaturation((hsl.saturation * 0.35).clamp(0.12, 0.32))
            .withLightness(0.14)
            .toColor();

    final gradientTop = isOled
        ? const Color(0xFF0A0A0A)
        : hsl
            .withSaturation((hsl.saturation * 0.55).clamp(0.20, 0.50))
            .withLightness(0.16)
            .toColor();

    final gradientBottom = isOled ? Colors.black : background;

    final base = AestheticTokens.forPreset(preset, primaryColor: primary);

    return AestheticTokens(
      preset: preset,
      primaryColor: primary,
      secondaryColor: secondary,
      surfaceColor: preset == AestheticPreset.macOSGlass
          ? primary.withValues(alpha: 0.14)
          : surface,
      backgroundColor: background,
      backgroundGradientColors: [gradientTop, gradientBottom],
      lyricAccentColor: lyricAccent,
      glassBlurSigma: base.glassBlurSigma,
      glassOpacity: base.glassOpacity,
      cardRadius: base.cardRadius,
      isOledDark: isOled,
      enableJuicySpring: base.enableJuicySpring,
    );
  }

  /// Generates [AestheticTokens] from a [MoodType].
  static AestheticTokens fromMood(
    MoodType mood, {
    AestheticPreset preset = AestheticPreset.macOSGlass,
  }) {
    final seed = _moodSeedColors[mood] ?? const Color(0xFF6366F1);
    debugPrint('[DynamicThemeGenerator] Generating theme for mood: ${mood.label}');
    return fromSeedColor(seed, preset: preset);
  }

  /// Extracts dominant color from [imageProvider] and generates [AestheticTokens].
  static Future<AestheticTokens> fromAlbumArt(
    ImageProvider imageProvider, {
    AestheticPreset preset = AestheticPreset.material3Dynamic,
  }) async {
    final dominant = await PaletteExtractor.extractDominantColor(imageProvider);
    debugPrint('[DynamicThemeGenerator] Extracted album art seed: $dominant');
    return fromSeedColor(dominant, preset: preset);
  }
}
