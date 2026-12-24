import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pyro_music/features/player/presentation/widgets/audio_effects_dialog.dart';
import 'package:pyro_music/features/player/providers/sleep_timer_provider.dart';
import 'package:pyro_music/features/player/services/audio_service.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';

class PlaybackSettings extends ConsumerStatefulWidget {
  const PlaybackSettings({super.key});

  @override
  ConsumerState<PlaybackSettings> createState() => _PlaybackSettingsState();
}

class _PlaybackSettingsState extends ConsumerState<PlaybackSettings> {
  bool _gaplessEnabled = true;
  String _replayGainMode = 'track';

  @override
  void initState() {
    super.initState();
    _loadAudioPrefs();
  }

  Future<void> _loadAudioPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final normDefault =
          ref.read(userPreferencesProvider).value?.volumeNormalization ??
              true;
      if (!mounted) return;
      setState(() {
        _gaplessEnabled =
            prefs.getBool(AudioEffectsPrefKeys.gaplessEnabled) ?? true;
        _replayGainMode =
            prefs.getString(AudioEffectsPrefKeys.replayGainMode) ??
                (normDefault ? 'track' : 'off');
      });
    } catch (e) {
      debugPrint('[PlaybackSettings] Failed to load audio prefs: $e');
    }
  }

  Future<void> _setGapless(bool value) async {
    setState(() => _gaplessEnabled = value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AudioEffectsPrefKeys.gaplessEnabled, value);
      debugPrint('[PlaybackSettings] Gapless playback: $value');
    } catch (e) {
      debugPrint('[PlaybackSettings] Failed to save gapless: $e');
    }
  }

  Future<void> _setReplayGainMode(String mode) async {
    setState(() => _replayGainMode = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AudioEffectsPrefKeys.replayGainMode, mode);
      await ref
          .read(userPreferencesProvider.notifier)
          .setVolumeNormalization(mode != 'off');
      debugPrint('[PlaybackSettings] ReplayGain mode: $mode');
    } catch (e) {
      debugPrint('[PlaybackSettings] Failed to save ReplayGain mode: $e');
    }
  }

  Future<void> _openAudioEffectsDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const AudioEffectsDialog(),
    );
    if (mounted) {
      await _loadAudioPrefs();
    }
  }

  void _showSleepTimerDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sleep_timer),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.off),
              onTap: () {
                ref.read(sleepTimerProvider.notifier).cancelTimer();
                Navigator.pop(context);
              },
            ),
            ...[15, 30, 45, 60, 90].map(
              (mins) => ListTile(
                title: Text(l10n.minutes(mins)),
                onTap: () {
                  ref
                      .read(sleepTimerProvider.notifier)
                      .startTimer(Duration(minutes: mins));
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final preferencesAsync = ref.watch(userPreferencesProvider);
    AudioService? audioService;
    try {
      audioService = provider.Provider.of<AudioService>(context, listen: false);
    } catch (_) {
      audioService = null;
    }
    final sleepTimerState = ref.watch(sleepTimerProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      color: theme.brightness == Brightness.dark
          ? cs.surfaceContainerHigh.withValues(alpha: 0.45)
          : cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: preferencesAsync.when(
          data: (preferences) {
            final qualityValue = audioService?.currentQuality ??
                preferences.audioQuality;
            final safeQuality = const ['low', 'medium', 'high']
                    .contains(qualityValue)
                ? qualityValue
                : 'high';
            final crossfadeSecs = preferences.crossfadeDuration.clamp(0, 12);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.high_quality_rounded, color: cs.primary),
                  title: Text(l10n.audio_quality),
                  subtitle: Text(l10n.select_audio_quality),
                  trailing: DropdownButton<String>(
                    value: safeQuality,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: 'low',
                        child: Text(l10n.low_quality),
                      ),
                      DropdownMenuItem(
                        value: 'medium',
                        child: Text(l10n.medium_quality),
                      ),
                      DropdownMenuItem(
                        value: 'high',
                        child: Text(l10n.high_quality),
                      ),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        await ref
                            .read(userPreferencesProvider.notifier)
                            .setAudioQuality(value);
                        debugPrint(
                          '[PlaybackSettings] Quality selected: $value',
                        );
                      }
                    },
                  ),
                ),
                Divider(
                  height: 8,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(Icons.all_inclusive_rounded, color: cs.primary),
                  title: const Text('无缝播放 (Gapless)'),
                  subtitle: const Text('消除曲目切换时的静音间隙'),
                  value: _gaplessEnabled,
                  onChanged: _setGapless,
                ),
                Divider(
                  height: 8,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.surround_sound_rounded, color: cs.primary),
                  title: const Text('ReplayGain 音量标准化'),
                  subtitle: const Text('自动平衡曲目或专辑间的响度差异'),
                  trailing: DropdownButton<String>(
                    value: _replayGainMode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'off', child: Text('关闭')),
                      DropdownMenuItem(value: 'track', child: Text('曲目')),
                      DropdownMenuItem(value: 'album', child: Text('专辑')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _setReplayGainMode(value);
                      }
                    },
                  ),
                ),
                Divider(
                  height: 8,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.compare_arrows_rounded,
                              size: 20, color: cs.primary),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.crossfade,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                Text(
                                  l10n.crossfade_description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: crossfadeSecs > 0
                                  ? cs.primaryContainer
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              crossfadeSecs == 0
                                  ? l10n.off
                                  : l10n.seconds(crossfadeSecs),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: crossfadeSecs > 0
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: crossfadeSecs.toDouble(),
                        min: 0,
                        max: 12,
                        divisions: 12,
                        onChanged: (value) async {
                          final secs = value.round();
                          final duration = Duration(seconds: secs);
                          await ref
                              .read(userPreferencesProvider.notifier)
                              .setCrossfadeDuration(secs);
                          await audioService?.applyCrossfadeEffect(duration);
                        },
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 8,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.timer_rounded, color: cs.primary),
                  title: Text(l10n.sleep_timer),
                  subtitle: Text(
                    sleepTimerState.isActive
                        ? '${l10n.sleep_timer_description} (${sleepTimerState.remainingTime.inMinutes}:${(sleepTimerState.remainingTime.inSeconds % 60).toString().padLeft(2, '0')})'
                        : l10n.sleep_timer_description,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showSleepTimerDialog(context, l10n),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _openAudioEffectsDialog(context),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('打开专业音效与播放控制台'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
