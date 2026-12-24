import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/core/services/equalizer_service.dart';
import 'package:pyro_music/features/player/presentation/widgets/audio_effects_dialog.dart';
import 'package:pyro_music/features/player/providers/equalizer_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';

class EqualizerSettings extends ConsumerWidget {
  const EqualizerSettings({super.key});

  static const List<int> _frequencies = [
    31,
    62,
    125,
    250,
    500,
    1000,
    2000,
    4000,
    8000,
    16000,
  ];

  static const Map<EqualizerPreset, String> _presetLabels = {
    EqualizerPreset.flat: '平坦',
    EqualizerPreset.pop: '流行',
    EqualizerPreset.rock: '摇滚',
    EqualizerPreset.jazz: '爵士',
    EqualizerPreset.classical: '古典',
    EqualizerPreset.vocalBoost: '人声',
    EqualizerPreset.bassBoost: '重低音',
    EqualizerPreset.electronic: '电子',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(equalizerProvider);
    final notifier = ref.read(equalizerProvider.notifier);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      color: isDark
          ? cs.surfaceContainerHigh.withValues(alpha: 0.45)
          : cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.equalizer_rounded,
                    color: cs.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.equalizer,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        l10n.enable_equalizer,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: state.isEnabled,
                  onChanged: (value) {
                    notifier.setEnabled(value);
                    debugPrint('[EqualizerSettings] EQ enabled: $value');
                  },
                ),
              ],
            ),
            if (state.isEnabled) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _presetLabels.entries.map((entry) {
                  final preset = entry.key;
                  final selected = state.currentPreset == preset;
                  return ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    visualDensity: VisualDensity.compact,
                    selectedColor: cs.primaryContainer,
                    backgroundColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                    onSelected: (isSelected) {
                      if (isSelected) {
                        notifier.applyPreset(preset);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Container(
                height: 220,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.bandLevels.length,
                  itemBuilder: (context, index) {
                    final level = state.bandLevels[index].clamp(-10.0, 10.0);
                    final label = level >= 0
                        ? '+${level.toStringAsFixed(0)}dB'
                        : '${level.toStringAsFixed(0)}dB';
                    return SizedBox(
                      width: 48,
                      child: Column(
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color:
                                  level == 0 ? cs.onSurfaceVariant : cs.primary,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Expanded(
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 14,
                                  ),
                                  activeTrackColor: cs.primary,
                                  inactiveTrackColor:
                                      cs.outlineVariant.withValues(alpha: 0.5),
                                ),
                                child: Slider(
                                  value: level,
                                  min: -10.0,
                                  max: 10.0,
                                  divisions: 20,
                                  onChanged: (value) =>
                                      notifier.setBandLevel(index, value),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            index < _frequencies.length
                                ? (_frequencies[index] >= 1000
                                    ? '${(_frequencies[index] / 1000).toStringAsFixed(0)}k'
                                    : '${_frequencies[index]}')
                                : 'B${index + 1}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        notifier.applyPreset(EqualizerPreset.flat),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('重置平坦'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => const AudioEffectsDialog(),
                );
              },
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('打开专业音效控制台'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
