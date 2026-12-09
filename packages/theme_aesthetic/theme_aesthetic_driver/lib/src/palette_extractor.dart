import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

/// Driver utility to extract vibrant/dominant colors from album cover Provider.
class PaletteExtractor {
  static Future<Color> extractDominantColor(ImageProvider imageProvider) async {
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 16,
      );
      return palette.vibrantColor?.color ??
          palette.dominantColor?.color ??
          const Color(0xFF6366F1);
    } catch (_) {
      return const Color(0xFF6366F1);
    }
  }
}
