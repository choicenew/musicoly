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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final onSurface = cs.onSurface;
    final onSurfaceMuted = cs.onSurfaceVariant;
    final chipBg = isDark
        ? cs.surfaceContainerHigh
        : cs.surfaceContainerHighest.withValues(alpha: 0.7);
    final cardBg = isDark
        ? cs.surfaceContainerLow
        : cs.surfaceContainerLowest;
    final borderColor = cs.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: currentTokens.backgroundGradientColors,
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.surfaceContainerLowest,
                  cs.primaryContainer.withValues(alpha: 0.22),
                ],
              ),
        borderRadius: BorderRadius.circular(currentTokens.cardRadius),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, color: cs.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                '主题与氛围预设',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                ),
              ),
              const Spacer(),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '界面风格',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: onSurfaceMuted),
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
                selectedColor: cs.primaryContainer,
                backgroundColor: chipBg,
                checkmarkColor: cs.onPrimaryContainer,
                side: BorderSide(
                  color: isSelected ? cs.primary : borderColor,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? cs.onPrimaryContainer : onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
          Text(
            '氛围配色',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: onSurfaceMuted),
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
                selectedColor: cs.secondaryContainer,
                backgroundColor: chipBg,
                checkmarkColor: cs.onSecondaryContainer,
                side: BorderSide(
                  color: isSelected ? cs.secondary : borderColor,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? cs.onSecondaryContainer : onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
          Text(
            '主题强调色',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: onSurfaceMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: _defaultSwatches.map((color) {
              final isSelected =
                  currentTokens.primaryColor.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () {
                  debugPrint('[ThemeSwitcherUI] Seed color selected: $color');
                  onSeedColorSelected?.call(color);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? onSurface : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.45),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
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
