import 'package:flutter/material.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';

/// Interactive Theme Switcher UI widget (Folia / Feishin style).
///
/// Allows users to switch [AestheticPreset]s, select a [MoodType] for
/// dynamic theme generation, or pick a custom seed [Color] swatch.
class ThemeSwitcherUI extends StatelessWidget {
  final AestheticTokens currentTokens;
  final MoodType? selectedMood;
  final ValueChanged<AestheticPreset>? onPresetSelected;
  final ValueChanged<MoodType>? onMoodSelected;
  final ValueChanged<Color>? onSeedColorSelected;

  static const List<Color> _defaultSwatches = [
    Color(0xFF6366F1),
    Color(0xFF38BDF8),
    Color(0xFFF43F5E),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];

  const ThemeSwitcherUI({
    super.key,
    required this.currentTokens,
    this.selectedMood,
    this.onPresetSelected,
    this.onMoodSelected,
    this.onSeedColorSelected,
  });

  String _presetLabel(AestheticPreset preset) {
    switch (preset) {
      case AestheticPreset.macOSGlass:
        return 'macOS Glass';
      case AestheticPreset.minimalWeb:
        return 'Minimal Web';
      case AestheticPreset.darkOLED:
        return 'Dark OLED';
      case AestheticPreset.material3Dynamic:
        return 'Material 3 Dynamic';
      case AestheticPreset.juicyPhysics:
        return 'Juicy Physics';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: currentTokens.backgroundGradientColors,
        ),
        borderRadius: BorderRadius.circular(currentTokens.cardRadius),
        border: Border.all(
          color: currentTokens.primaryColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, color: currentTokens.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Theme & Mood',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: currentTokens.lyricAccentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Aesthetic Preset',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AestheticPreset.values.map((preset) {
              final isSelected = preset == currentTokens.preset;
              return ChoiceChip(
                label: Text(_presetLabel(preset)),
                selected: isSelected,
                selectedColor: currentTokens.primaryColor.withValues(alpha: 0.35),
                backgroundColor: currentTokens.surfaceColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  debugPrint('[ThemeSwitcherUI] Preset selected: ${preset.name}');
                  onPresetSelected?.call(preset);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Mood',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MoodType.values.map((mood) {
              final isSelected = mood == selectedMood;
              return ChoiceChip(
                label: Text(mood.label),
                selected: isSelected,
                selectedColor: currentTokens.secondaryColor.withValues(alpha: 0.35),
                backgroundColor: currentTokens.surfaceColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  debugPrint('[ThemeSwitcherUI] Mood selected: ${mood.label}');
                  onMoodSelected?.call(mood);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Seed Color',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: _defaultSwatches.map((color) {
              final isSelected =
                  currentTokens.primaryColor.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () {
                  debugPrint('[ThemeSwitcherUI] Seed color selected: $color');
                  onSeedColorSelected?.call(color);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
