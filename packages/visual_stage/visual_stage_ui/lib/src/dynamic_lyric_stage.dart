import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:visual_stage_driver/visual_stage_driver.dart';
import 'package:visual_stage_protocol/visual_stage_protocol.dart';

/// Visual styling metadata for each of the 8 dynamic lyric stage presets.
class _StagePresetStyle {
  final StageThemePreset preset;
  final String label;
  final String englishLabel;
  final IconData icon;
  final List<Color> darkGradient;
  final List<Color> lightGradient;
  final Color accentColor;
  final Color secondaryAccent;
  final Color ringColor;

  const _StagePresetStyle({
    required this.preset,
    required this.label,
    required this.englishLabel,
    required this.icon,
    required this.darkGradient,
    required this.lightGradient,
    required this.accentColor,
    required this.secondaryAccent,
    required this.ringColor,
  });

  String get tooltip => '$label · $englishLabel';
}

/// Curated 8-theme Folia-inspired dynamic lyric PV stage presets.
const List<_StagePresetStyle> _kStagePresetStyles = [
  _StagePresetStyle(
    preset: StageThemePreset.aurora,
    label: '极光',
    englishLabel: 'Aurora',
    icon: Icons.auto_awesome_rounded,
    darkGradient: [Color(0xFF0A1024), Color(0xFF1A1946), Color(0xFF0B253A)],
    lightGradient: [Color(0xFFEEF2FF), Color(0xFFE0E7FF), Color(0xFFECFEFF)],
    accentColor: Color(0xFF818CF8),
    secondaryAccent: Color(0xFF2DD4BF),
    ringColor: Color(0xFFA5B4FC),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.midnightVinyl,
    label: '黑胶',
    englishLabel: 'Vinyl',
    icon: Icons.album_rounded,
    darkGradient: [Color(0xFF0E0D0C), Color(0xFF231912), Color(0xFF151210)],
    lightGradient: [Color(0xFFFBF7F2), Color(0xFFF5EBD9), Color(0xFFEDE4D7)],
    accentColor: Color(0xFFD97706),
    secondaryAccent: Color(0xFFF59E0B),
    ringColor: Color(0xFFFBBF24),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.neonCyber,
    label: '霓虹',
    englishLabel: 'Neon',
    icon: Icons.bolt_rounded,
    darkGradient: [Color(0xFF08091A), Color(0xFF1D0A33), Color(0xFF092236)],
    lightGradient: [Color(0xFFECFEFF), Color(0xFFFDF2F8), Color(0xFFF0F9FF)],
    accentColor: Color(0xFF00D8C6),
    secondaryAccent: Color(0xFFF15BB5),
    ringColor: Color(0xFF38BDF8),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.minimalMonochrome,
    label: '极简',
    englishLabel: 'Minimal',
    icon: Icons.contrast_rounded,
    darkGradient: [Color(0xFF0A0A0B), Color(0xFF18181B), Color(0xFF101012)],
    lightGradient: [Color(0xFFFAFAFA), Color(0xFFF4F4F5), Color(0xFFE4E4E7)],
    accentColor: Color(0xFF94A3B8),
    secondaryAccent: Color(0xFFCBD5E1),
    ringColor: Color(0xFFE2E8F0),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.sunsetGlow,
    label: '落日',
    englishLabel: 'Sunset',
    icon: Icons.wb_twilight_rounded,
    darkGradient: [Color(0xFF240C18), Color(0xFF4C1D24), Color(0xFF2D1B12)],
    lightGradient: [Color(0xFFFFF7ED), Color(0xFFFFE4E6), Color(0xFFFEF3C7)],
    accentColor: Color(0xFFFB7185),
    secondaryAccent: Color(0xFFFB923C),
    ringColor: Color(0xFFFDBA74),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.deepOcean,
    label: '赛博',
    englishLabel: 'Cyber',
    icon: Icons.hexagon_outlined,
    darkGradient: [Color(0xFF041729), Color(0xFF0D2847), Color(0xFF082F3D)],
    lightGradient: [Color(0xFFF0F9FF), Color(0xFFE0F2FE), Color(0xFFCCFBF1)],
    accentColor: Color(0xFF0EA5E9),
    secondaryAccent: Color(0xFF22D3EE),
    ringColor: Color(0xFF38BDF8),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.emeraldForest,
    label: '森屿',
    englishLabel: 'Forest',
    icon: Icons.park_rounded,
    darkGradient: [Color(0xFF051F19), Color(0xFF0D3328), Color(0xFF092226)],
    lightGradient: [Color(0xFFECFDF5), Color(0xFFD1FAE5), Color(0xFFE6FFFA)],
    accentColor: Color(0xFF10B981),
    secondaryAccent: Color(0xFF34D399),
    ringColor: Color(0xFF6EE7B7),
  ),
  _StagePresetStyle(
    preset: StageThemePreset.sakuraDream,
    label: '丝绒',
    englishLabel: 'Velvet',
    icon: Icons.local_florist_rounded,
    darkGradient: [Color(0xFF220C1F), Color(0xFF421134), Color(0xFF1E0E2A)],
    lightGradient: [Color(0xFFFDF2F8), Color(0xFFFCE7F3), Color(0xFFF5F3FF)],
    accentColor: Color(0xFFEC4899),
    secondaryAccent: Color(0xFFA855F7),
    ringColor: Color(0xFFF472B6),
  ),
];

_StagePresetStyle _styleForPreset(StageThemePreset preset) {
  for (final style in _kStagePresetStyles) {
    if (style.preset == preset) return style;
  }
  return _kStagePresetStyles.first;
}

/// A dynamic, beat-reactive lyric PV stage with 8 curated visual presets,
/// subtle animated ambient gradient backdrop, gentle breathing glow ring,
/// optional 3D particle overlay, and a compact preset switcher pill bar.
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
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    _currentPreset = widget.initialPreset;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled != _tickerEnabled || (!_controller.isAnimating && enabled)) {
      _tickerEnabled = enabled;
      if (_tickerEnabled) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void didUpdateWidget(covariant DynamicLyricStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPreset != widget.initialPreset &&
        widget.initialPreset != _currentPreset) {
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
    final style = _styleForPreset(preset);
    debugPrint(
      'DynamicLyricStage: switched theme to ${style.label} (${preset.name})',
    );
    widget.onThemeChanged?.call(preset);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final config = StageConfig.fromPreset(_currentPreset);
    final style = _styleForPreset(_currentPreset);
    final clampedBeat = widget.beatIntensity.clamp(0.0, 1.0);
    final baseColors = isDark ? style.darkGradient : style.lightGradient;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Subtle animated multi-stop ambient gradient backdrop
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final phase = _controller.value * 2 * math.pi;
              final driftX = math.cos(phase) * 0.45;
              final driftY = math.sin(phase) * 0.45;

              final midTint = Color.lerp(
                baseColors[1],
                style.accentColor,
                isDark ? (0.14 + clampedBeat * 0.14) : (0.08 + clampedBeat * 0.08),
              )!;

              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.8 + driftX, -0.9 + driftY * 0.6),
                    end: Alignment(0.8 - driftX * 0.7, 0.9 - driftY),
                    colors: [
                      baseColors[0],
                      midTint,
                      baseColors[2],
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                ),
                child: CustomPaint(
                  painter: _AmbientBackdropPainter(
                    phase: phase,
                    accentColor: style.accentColor,
                    secondaryAccent: style.secondaryAccent,
                    beatIntensity: clampedBeat,
                    isDark: isDark,
                  ),
                ),
              );
            },
          ),
        ),

        // 2. Gentle breathing glow ring (pure Canvas, headless GL / xvfb safe)
        RepaintBoundary(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final phase = _controller.value * 2 * math.pi;
                return CustomPaint(
                  painter: _BreathingGlowRingPainter(
                    phase: phase,
                    ringColor: style.ringColor,
                    secondaryColor: style.secondaryAccent,
                    beatIntensity: clampedBeat,
                    isDark: isDark,
                    isVinyl: _currentPreset == StageThemePreset.midnightVinyl,
                  ),
                );
              },
            ),
          ),
        ),

        // 3. Optional beat-reactive 3D particle overlay from visual_stage_driver
        if (widget.enableParticles && config.enable3DParticles)
          RepaintBoundary(
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.78 : 0.42,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final scale =
                        1.0 + clampedBeat * 0.06 * config.spectrumSensitivity;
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
              ),
            ),
          ),

        // 4. Subtle readability scrim so lyrics remain high-contrast in both modes
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.15,
                colors: [
                  Colors.transparent,
                  isDark
                      ? Colors.black.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.16),
                ],
                stops: const [0.45, 1.0],
              ),
            ),
          ),
        ),

        // 5. Main lyric/stage content
        widget.child,

        // 6. Sleek compact 8-theme preset switcher pill bar
        if (widget.showThemeSwitcher)
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: SafeArea(
              top: false,
              child: Center(
                child: _CompactPresetSwitcherBar(
                  selectedPreset: _currentPreset,
                  isDark: isDark,
                  onSelected: _selectPreset,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Paints soft, slowly drifting radial light pools without blur shaders.
class _AmbientBackdropPainter extends CustomPainter {
  final double phase;
  final Color accentColor;
  final Color secondaryAccent;
  final double beatIntensity;
  final bool isDark;

  const _AmbientBackdropPainter({
    required this.phase,
    required this.accentColor,
    required this.secondaryAccent,
    required this.beatIntensity,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final maxDim = math.max(size.width, size.height);
    final baseAlpha = isDark ? 0.20 : 0.16;
    final beatBoost = beatIntensity * (isDark ? 0.12 : 0.08);

    // Primary drifting ambient orb
    final orb1Center = Offset(
      size.width * (0.28 + 0.16 * math.cos(phase)),
      size.height * (0.26 + 0.12 * math.sin(phase)),
    );
    final orb1Radius = maxDim * (0.48 + 0.04 * math.sin(phase * 2));
    final orb1Paint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: baseAlpha + beatBoost),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: orb1Center, radius: orb1Radius));
    canvas.drawCircle(orb1Center, orb1Radius, orb1Paint);

    // Secondary drifting ambient orb (counter-phase)
    final orb2Center = Offset(
      size.width * (0.74 - 0.15 * math.cos(phase * 0.8 + 1.2)),
      size.height * (0.72 - 0.12 * math.sin(phase * 0.9 + 0.7)),
    );
    final orb2Radius = maxDim * (0.44 + 0.05 * math.cos(phase * 1.5));
    final orb2Paint = Paint()
      ..shader = RadialGradient(
        colors: [
          secondaryAccent.withValues(alpha: (baseAlpha * 0.85) + beatBoost * 0.7),
          secondaryAccent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: orb2Center, radius: orb2Radius));
    canvas.drawCircle(orb2Center, orb2Radius, orb2Paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientBackdropPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.secondaryAccent != secondaryAccent ||
        oldDelegate.beatIntensity != beatIntensity ||
        oldDelegate.isDark != isDark;
  }
}

/// Paints a gentle breathing glow ring in the center of the stage.
/// Uses radial gradients and stroked arcs only (no heavy MaskFilter/GLSL shaders).
class _BreathingGlowRingPainter extends CustomPainter {
  final double phase;
  final Color ringColor;
  final Color secondaryColor;
  final double beatIntensity;
  final bool isDark;
  final bool isVinyl;

  const _BreathingGlowRingPainter({
    required this.phase,
    required this.ringColor,
    required this.secondaryColor,
    required this.beatIntensity,
    required this.isDark,
    required this.isVinyl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final minDim = math.min(size.width, size.height);
    final breath = 0.5 + 0.5 * math.sin(phase * 2);
    final baseRadius = minDim * (0.31 + breath * 0.03 + beatIntensity * 0.045);

    // Soft diffused halo ring behind lyrics
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          ringColor.withValues(
            alpha: (isDark ? 0.14 : 0.12) + breath * 0.06 + beatIntensity * 0.08,
          ),
          Colors.transparent,
        ],
        stops: const [0.62, 0.82, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: baseRadius * 1.24),
      );
    canvas.drawCircle(center, baseRadius * 1.24, haloPaint);

    // Crisp outer breathing ring
    final ringStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 + beatIntensity * 0.8
      ..color = ringColor.withValues(
        alpha: (isDark ? 0.26 : 0.28) + breath * 0.14 + beatIntensity * 0.18,
      );
    canvas.drawCircle(center, baseRadius, ringStroke);

    // Subtle secondary counter-breathing inner ring
    final innerRadius = baseRadius * (isVinyl ? 0.82 : 0.88 - breath * 0.02);
    final innerStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = secondaryColor.withValues(
        alpha: (isDark ? 0.16 : 0.18) + (1 - breath) * 0.08,
      );
    canvas.drawCircle(center, innerRadius, innerStroke);

    // Extra subtle vinyl groove for the 黑胶 (Vinyl) preset
    if (isVinyl) {
      final groovePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = ringColor.withValues(alpha: isDark ? 0.12 : 0.16);
      canvas.drawCircle(center, baseRadius * 0.68, groovePaint);
      canvas.drawCircle(center, baseRadius * 0.56, groovePaint);
    }

    // Slow sweeping highlight arc along the breathing ring
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0 + beatIntensity * 1.0
      ..color = ringColor.withValues(
        alpha: (isDark ? 0.48 : 0.45) + beatIntensity * 0.22,
      );
    final rect = Rect.fromCircle(center: center, radius: baseRadius);
    canvas.drawArc(rect, phase - 0.6, 0.85, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _BreathingGlowRingPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.beatIntensity != beatIntensity ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isVinyl != isVinyl;
  }
}

/// Sleek, compact horizontal pill switcher bar for the 8 stage presets.
class _CompactPresetSwitcherBar extends StatelessWidget {
  final StageThemePreset selectedPreset;
  final bool isDark;
  final ValueChanged<StageThemePreset> onSelected;

  const _CompactPresetSwitcherBar({
    required this.selectedPreset,
    required this.isDark,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final containerBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.82);
    final containerBorder = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.08);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.42)
        : Colors.black.withValues(alpha: 0.10);

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      constraints: const BoxConstraints(maxWidth: 620),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: containerBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          physics: const BouncingScrollPhysics(),
          itemCount: _kStagePresetStyles.length,
          separatorBuilder: (_, __) => const SizedBox(width: 4),
          itemBuilder: (context, index) {
            final style = _kStagePresetStyles[index];
            final isSelected = style.preset == selectedPreset;

            final pillBg = isSelected
                ? style.accentColor.withValues(alpha: isDark ? 0.28 : 0.18)
                : Colors.transparent;
            final pillBorder = isSelected
                ? style.accentColor.withValues(alpha: isDark ? 0.90 : 0.80)
                : Colors.transparent;
            final labelColor = isSelected
                ? (isDark ? Colors.white : const Color(0xFF0F172A))
                : (isDark
                    ? Colors.white.withValues(alpha: 0.72)
                    : const Color(0xFF334155));

            return Tooltip(
              message: style.tooltip,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSelected(style.preset),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: pillBorder,
                        width: isSelected ? 1.2 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                style.accentColor,
                                style.secondaryAccent,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: style.accentColor
                                          .withValues(alpha: 0.65),
                                      blurRadius: 6,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          style.label,
                          style: TextStyle(
                            color: labelColor,
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            letterSpacing: 0.2,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
