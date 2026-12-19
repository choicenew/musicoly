import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:visual_stage_driver/visual_stage_driver.dart';
import 'package:visual_stage_protocol/visual_stage_protocol.dart';

/// A dynamic, beat-reactive lyric stage with an animated multi-stop gradient
/// background, 3D particle overlay, and an 8-theme preset switcher bar.
class DynamicLyricStage extends StatefulWidget {
  final Widget child;
  final StageThemePreset initialPreset;
  final ValueChanged<StageThemePreset>? onThemeChanged;
  final double beatIntensity;
  final bool showThemeSwitcher;
  final bool enableParticles;

  const DynamicLyricStage({
    super.key,
    required this.child,
    this.initialPreset = StageThemePreset.aurora,
    this.onThemeChanged,
    this.beatIntensity = 0.0,
    this.showThemeSwitcher = true,
    this.enableParticles = true,
  });

  @override
  State<DynamicLyricStage> createState() => _DynamicLyricStageState();
}

class _DynamicLyricStageState extends State<DynamicLyricStage>
    with SingleTickerProviderStateMixin {
  late StageThemePreset _currentPreset;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _currentPreset = widget.initialPreset;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant DynamicLyricStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPreset != widget.initialPreset) {
      _currentPreset = widget.initialPreset;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPreset(StageThemePreset preset) {
    if (_currentPreset == preset) return;
    setState(() {
      _currentPreset = preset;
    });
    debugPrint('DynamicLyricStage: switched theme to ${preset.name}');
    widget.onThemeChanged?.call(preset);
  }

  String _presetLabel(StageThemePreset preset) {
    switch (preset) {
      case StageThemePreset.aurora:
        return 'Aurora';
      case StageThemePreset.neonCyber:
        return 'Neon Cyber';
      case StageThemePreset.midnightVinyl:
        return 'Midnight Vinyl';
      case StageThemePreset.sakuraDream:
        return 'Sakura Dream';
      case StageThemePreset.sunsetGlow:
        return 'Sunset Glow';
      case StageThemePreset.deepOcean:
        return 'Deep Ocean';
      case StageThemePreset.emeraldForest:
        return 'Emerald Forest';
      case StageThemePreset.minimalMonochrome:
        return 'Monochrome';
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = StageConfig.fromPreset(_currentPreset);
    final clampedBeat = widget.beatIntensity.clamp(0.0, 1.0);
    final bgColors = config.backgroundGradient;
    final accentColor = config.particleColors.isNotEmpty
        ? config.particleColors.first
        : config.activeLyricColor;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Animated multi-stop gradient background
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value * 2 * math.pi;
            final begin = Alignment(
              math.cos(t) * 0.6,
              math.sin(t) * 0.6,
            );
            final end = Alignment(
              -math.cos(t) * 0.6,
              -math.sin(t) * 0.6,
            );
            final midColor = Color.lerp(
              bgColors.first,
              accentColor,
              0.12 + clampedBeat * 0.18,
            )!;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: begin,
                  end: end,
                  colors: [
                    bgColors.first,
                    midColor,
                    bgColors.last,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),

        // Beat-reactive 3D particle overlay
        if (widget.enableParticles && config.enable3DParticles)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final scale = 1.0 + clampedBeat * 0.08 * config.spectrumSensitivity;
              return Transform.scale(
                scale: scale,
                child: CustomPaint(
                  painter: Particle3DPainter(
                    animationValue: _controller.value,
                    config: config,
                  ),
                ),
              );
            },
          ),

        // Main lyric/stage content
        widget.child,

        // 8-theme switcher bar
        if (widget.showThemeSwitcher)
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: StageThemePreset.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final preset = StageThemePreset.values[index];
                    final presetConfig = StageConfig.fromPreset(preset);
                    final isSelected = preset == _currentPreset;
                    final dotColor = presetConfig.particleColors.isNotEmpty
                        ? presetConfig.particleColors.first
                        : presetConfig.activeLyricColor;

                    return GestureDetector(
                      onTap: () => _selectPreset(preset),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? dotColor.withValues(alpha: 0.28)
                              : Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? dotColor
                                : Colors.white.withValues(alpha: 0.18),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _presetLabel(preset),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
