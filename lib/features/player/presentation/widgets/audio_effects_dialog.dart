import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pyro_music/core/services/equalizer_service.dart';
import 'package:pyro_music/features/player/providers/equalizer_provider.dart';
import 'package:pyro_music/features/player/services/audio_service.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';

/// SharedPreferences keys used for extended pro playback controls.
class AudioEffectsPrefKeys {
  static const replayGainMode = 'audio_fx_replay_gain_mode';
  static const replayGainPreamp = 'audio_fx_replay_gain_preamp';
  static const volumeBoostEnabled = 'audio_fx_volume_boost_enabled';
  static const volumeBoostPercent = 'audio_fx_volume_boost_percent';
  static const gaplessEnabled = 'audio_fx_gapless_enabled';
  static const exclusiveAudio = 'audio_fx_exclusive_audio';
}

/// 专业音效与播放控制台 (10-Band EQ, ReplayGain, Volume Boost, Speed/Pitch, Gapless & Crossfade)
class AudioEffectsDialog extends ConsumerStatefulWidget {
  const AudioEffectsDialog({super.key});

  @override
  ConsumerState<AudioEffectsDialog> createState() => _AudioEffectsDialogState();
}

class _AudioEffectsDialogState extends ConsumerState<AudioEffectsDialog> {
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

  static const List<double> _quickSpeeds = [0.75, 1.0, 1.25, 1.5, 2.0];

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

  static const Map<ReverbPreset, String> _reverbLabels = {
    ReverbPreset.none: '关闭',
    ReverbPreset.smallRoom: '小房间',
    ReverbPreset.largeHall: '大厅',
    ReverbPreset.concertHall: '音乐厅',
    ReverbPreset.stadium: '场馆',
  };

  String _replayGainMode = 'track'; // 'off' | 'track' | 'album'
  double _replayGainPreampDb = 0.0; // -6.0 ~ +6.0 dB
  bool _volumeBoostEnabled = false;
  double _volumeBoostPercent = 100.0; // 100 ~ 150%
  bool _gaplessEnabled = true;
  bool _exclusiveAudio = false;
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadExtendedPrefs();
  }

  Future<void> _loadExtendedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final normDefault =
          ref.read(userPreferencesProvider).value?.volumeNormalization ??
              true;
      if (!mounted) return;
      setState(() {
        _replayGainMode =
            prefs.getString(AudioEffectsPrefKeys.replayGainMode) ??
                (normDefault ? 'track' : 'off');
        _replayGainPreampDb =
            (prefs.getDouble(AudioEffectsPrefKeys.replayGainPreamp) ?? 0.0)
                .clamp(-6.0, 6.0);
        _volumeBoostEnabled =
            prefs.getBool(AudioEffectsPrefKeys.volumeBoostEnabled) ?? false;
        _volumeBoostPercent =
            (prefs.getDouble(AudioEffectsPrefKeys.volumeBoostPercent) ?? 100.0)
                .clamp(100.0, 150.0);
        _gaplessEnabled =
            prefs.getBool(AudioEffectsPrefKeys.gaplessEnabled) ?? true;
        _exclusiveAudio =
            prefs.getBool(AudioEffectsPrefKeys.exclusiveAudio) ?? false;
        _prefsLoaded = true;
      });
    } catch (e) {
      debugPrint('[AudioEffectsDialog] Failed to load prefs: $e');
      if (mounted) {
        setState(() => _prefsLoaded = true);
      }
    }
  }

  Future<void> _persistString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      debugPrint('[AudioEffectsDialog] Failed saving $key: $e');
    }
  }

  Future<void> _persistDouble(String key, double value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(key, value);
    } catch (e) {
      debugPrint('[AudioEffectsDialog] Failed saving $key: $e');
    }
  }

  Future<void> _persistBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint('[AudioEffectsDialog] Failed saving $key: $e');
    }
  }

  AudioService? _safeAudioService(BuildContext context) {
    try {
      return provider.Provider.of<AudioService>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  int _ratioToSemitones(double ratio) {
    if (ratio <= 0) return 0;
    return (12.0 * (math.log(ratio) / math.ln2)).round().clamp(-6, 6);
  }

  double _semitonesToRatio(int semitones) {
    return math.pow(2.0, semitones / 12.0).toDouble();
  }

  String _formatFrequency(int hz) {
    return hz >= 1000 ? '${(hz / 1000).toStringAsFixed(0)}k' : '$hz';
  }

  Future<void> _setReplayGainMode(String mode) async {
    setState(() => _replayGainMode = mode);
    await _persistString(AudioEffectsPrefKeys.replayGainMode, mode);
    await ref
        .read(userPreferencesProvider.notifier)
        .setVolumeNormalization(mode != 'off');
    debugPrint('[AudioEffectsDialog] ReplayGain mode: $mode');
  }

  Future<void> _setExclusiveAudio(bool enabled) async {
    setState(() => _exclusiveAudio = enabled);
    await _persistBool(AudioEffectsPrefKeys.exclusiveAudio, enabled);
    if (enabled) {
      await ref.read(userPreferencesProvider.notifier).setAudioQuality('high');
    }
    debugPrint('[AudioEffectsDialog] Exclusive audio preference: $enabled');
  }

  Future<void> _resetAll(BuildContext context) async {
    final eqNotifier = ref.read(equalizerProvider.notifier);
    final prefsNotifier = ref.read(userPreferencesProvider.notifier);
    final audioService = _safeAudioService(context);

    await eqNotifier.applyPreset(EqualizerPreset.flat);
    await eqNotifier.setBassBoost(0.0);
    await eqNotifier.setReverbPreset(ReverbPreset.none);
    await eqNotifier.setPlaybackSpeed(1.0);
    await eqNotifier.setPitchShift(1.0);
    await prefsNotifier.setCrossfadeDuration(0);
    await prefsNotifier.setVolumeNormalization(true);
    await audioService?.applyCrossfadeEffect(Duration.zero);

    setState(() {
      _replayGainMode = 'track';
      _replayGainPreampDb = 0.0;
      _volumeBoostEnabled = false;
      _volumeBoostPercent = 100.0;
      _gaplessEnabled = true;
      _exclusiveAudio = false;
    });

    await _persistString(AudioEffectsPrefKeys.replayGainMode, 'track');
    await _persistDouble(AudioEffectsPrefKeys.replayGainPreamp, 0.0);
    await _persistBool(AudioEffectsPrefKeys.volumeBoostEnabled, false);
    await _persistDouble(AudioEffectsPrefKeys.volumeBoostPercent, 100.0);
    await _persistBool(AudioEffectsPrefKeys.gaplessEnabled, true);
    await _persistBool(AudioEffectsPrefKeys.exclusiveAudio, false);
    debugPrint('[AudioEffectsDialog] All audio effects reset to defaults');
  }

  @override
  Widget build(BuildContext context) {
    final eqState = ref.watch(equalizerProvider);
    final eqNotifier = ref.read(equalizerProvider.notifier);
    final prefsAsync = ref.watch(userPreferencesProvider);
    final crossfadeSeconds =
        (prefsAsync.value?.crossfadeDuration ?? 0).clamp(0, 12);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final semitones = _ratioToSemitones(eqState.pitchShift);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final dialogWidth = screenWidth > 760 ? 680.0 : screenWidth * 0.94;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: cs.surface,
      surfaceTintColor: cs.surfaceTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, eqState, eqNotifier),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.5)),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildEqSection(context, eqState, eqNotifier),
                    const SizedBox(height: 14),
                    _buildReplayGainAndBoostSection(context),
                    const SizedBox(height: 14),
                    _buildSpeedPitchSection(
                      context,
                      eqState,
                      eqNotifier,
                      semitones,
                    ),
                    const SizedBox(height: 14),
                    _buildPlaybackEngineSection(context, crossfadeSeconds),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.5)),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    EqualizerState eqState,
    EqualizerNotifier eqNotifier,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primaryContainer,
                  cs.secondaryContainer,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.graphic_eq_rounded,
              color: cs.onPrimaryContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '专业音效与播放控制台',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '10段均衡器 · ReplayGain · 音量增强 · 变速变调 · 无缝播放',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Tooltip(
            message: eqState.isEnabled ? '关闭音效引擎' : '启用音效引擎',
            child: Switch(
              value: eqState.isEnabled,
              onChanged: (val) {
                eqNotifier.setEnabled(val);
                debugPrint('[AudioEffectsDialog] EQ enabled: $val');
              },
            ),
          ),
          IconButton(
            tooltip: '关闭',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? cs.surfaceContainerHigh.withValues(alpha: 0.45)
            : cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildValueBadge(BuildContext context, String text,
      {bool highlight = false}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlight
            ? cs.primaryContainer
            : cs.surfaceContainerHighest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: highlight ? cs.onPrimaryContainer : cs.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _buildEqSection(
    BuildContext context,
    EqualizerState eqState,
    EqualizerNotifier eqNotifier,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final enabled = eqState.isEnabled;

    return _buildSectionCard(
      context,
      icon: Icons.equalizer_rounded,
      title: '10 段均衡器 (Equalizer)',
      subtitle: enabled ? '拖动滑块精细调整频段增益 (-10 ~ +10 dB)' : '已旁路，开启右上角开关以应用音效',
      trailing: TextButton.icon(
        onPressed: enabled
            ? () => eqNotifier.applyPreset(EqualizerPreset.flat)
            : null,
        icon: const Icon(Icons.refresh_rounded, size: 16),
        label: const Text('重置'),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1.0 : 0.45,
        child: IgnorePointer(
          ignoring: !enabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 预设 Chips
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _presetLabels.entries.map((entry) {
                  final preset = entry.key;
                  final label = entry.value;
                  final isSelected = eqState.currentPreset == preset;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                    selectedColor: cs.primaryContainer,
                    backgroundColor: cs.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? cs.primary.withValues(alpha: 0.5)
                          : cs.outlineVariant.withValues(alpha: 0.5),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        eqNotifier.applyPreset(preset);
                        debugPrint(
                          '[AudioEffectsDialog] EQ preset applied: ${preset.name}',
                        );
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // 10 段垂直滑块
              Container(
                height: 208,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bandCount = eqState.bandLevels.length.clamp(1, 10);
                    final canFit = constraints.maxWidth >= 420;
                    final bandWidgets = List.generate(bandCount, (index) {
                      final level = eqState.bandLevels[index].clamp(-10.0, 10.0);
                      final formatted = level >= 0
                          ? '+${level.toStringAsFixed(0)}'
                          : level.toStringAsFixed(0);
                      final widget = SizedBox(
                        width: canFit ? null : 46,
                        child: Column(
                          children: [
                            Text(
                              formatted,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: level == 0
                                    ? cs.onSurfaceVariant
                                    : cs.primary,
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
                                      enabledThumbRadius: 6,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 12,
                                    ),
                                    activeTrackColor: cs.primary,
                                    inactiveTrackColor:
                                        cs.outlineVariant.withValues(alpha: 0.45),
                                  ),
                                  child: Slider(
                                    value: level,
                                    min: -10.0,
                                    max: 10.0,
                                    divisions: 20,
                                    onChanged: (val) =>
                                        eqNotifier.setBandLevel(index, val),
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              index < _frequencies.length
                                  ? _formatFrequency(_frequencies[index])
                                  : 'B${index + 1}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                      return canFit ? Expanded(child: widget) : widget;
                    });

                    if (canFit) {
                      return Row(children: bandWidgets);
                    }
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: bandWidgets),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 低音增强 + 空间混响
              Row(
                children: [
                  Text(
                    '低音增强 (Bass Boost)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  _buildValueBadge(
                    context,
                    '${(eqState.bassBoost * 100).round()}%',
                    highlight: eqState.bassBoost > 0,
                  ),
                ],
              ),
              Slider(
                value: eqState.bassBoost.clamp(0.0, 1.0),
                min: 0.0,
                max: 1.0,
                divisions: 20,
                onChanged: (val) => eqNotifier.setBassBoost(val),
              ),
              const SizedBox(height: 6),
              Text(
                '空间混响 (Reverb)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<ReverbPreset>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: ReverbPreset.values
                        .map(
                          (r) => ButtonSegment<ReverbPreset>(
                            value: r,
                            label: Text(_reverbLabels[r] ?? r.label),
                          ),
                        )
                        .toList(),
                    selected: {eqState.reverbPreset},
                    onSelectionChanged: (selected) {
                      eqNotifier.setReverbPreset(selected.first);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplayGainAndBoostSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rgEnabled = _replayGainMode != 'off';

    return _buildSectionCard(
      context,
      icon: Icons.surround_sound_rounded,
      title: 'ReplayGain 音量标准化与增益',
      subtitle: '自动平衡不同曲目或专辑之间的响度差异',
      trailing: !_prefsLoaded
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : _buildValueBadge(
              context,
              rgEnabled
                  ? (_replayGainMode == 'album' ? '专辑' : '曲目')
                  : '已关闭',
              highlight: rgEnabled,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              segments: const [
                ButtonSegment(value: 'off', label: Text('关闭')),
                ButtonSegment(value: 'track', label: Text('曲目')),
                ButtonSegment(value: 'album', label: Text('专辑')),
              ],
              selected: {_replayGainMode},
              onSelectionChanged: (selected) =>
                  _setReplayGainMode(selected.first),
            ),
          ),
          const SizedBox(height: 12),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 160),
            opacity: rgEnabled ? 1.0 : 0.45,
            child: IgnorePointer(
              ignoring: !rgEnabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '预增益 (Pre-gain)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const Spacer(),
                      _buildValueBadge(
                        context,
                        '${_replayGainPreampDb >= 0 ? '+' : ''}${_replayGainPreampDb.toStringAsFixed(1)} dB',
                        highlight: _replayGainPreampDb != 0.0,
                      ),
                    ],
                  ),
                  Slider(
                    value: _replayGainPreampDb,
                    min: -6.0,
                    max: 6.0,
                    divisions: 24,
                    onChanged: (val) =>
                        setState(() => _replayGainPreampDb = val),
                    onChangeEnd: (val) {
                      _persistDouble(
                        AudioEffectsPrefKeys.replayGainPreamp,
                        val,
                      );
                      debugPrint(
                        '[AudioEffectsDialog] ReplayGain preamp: ${val.toStringAsFixed(1)} dB',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Divider(
            height: 20,
            color: cs.outlineVariant.withValues(alpha: 0.45),
          ),
          Row(
            children: [
              Icon(
                Icons.volume_up_rounded,
                size: 18,
                color: _volumeBoostEnabled ? cs.primary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '音量增强 (Volume Boost)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      _volumeBoostEnabled && _volumeBoostPercent > 125
                          ? '较高增益可能出现削波失真，请注意保护听力'
                          : '允许最大输出超过 100% (最高 150%)',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _volumeBoostEnabled && _volumeBoostPercent > 125
                            ? cs.error
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _buildValueBadge(
                context,
                _volumeBoostEnabled
                    ? '${_volumeBoostPercent.round()}%'
                    : '100%',
                highlight: _volumeBoostEnabled && _volumeBoostPercent > 100,
              ),
              const SizedBox(width: 6),
              Switch(
                value: _volumeBoostEnabled,
                onChanged: (val) {
                  setState(() {
                    _volumeBoostEnabled = val;
                    if (!val) _volumeBoostPercent = 100.0;
                  });
                  _persistBool(AudioEffectsPrefKeys.volumeBoostEnabled, val);
                  if (!val) {
                    _persistDouble(
                      AudioEffectsPrefKeys.volumeBoostPercent,
                      100.0,
                    );
                  }
                  debugPrint('[AudioEffectsDialog] Volume boost enabled: $val');
                },
              ),
            ],
          ),
          if (_volumeBoostEnabled)
            Slider(
              value: _volumeBoostPercent,
              min: 100.0,
              max: 150.0,
              divisions: 50,
              onChanged: (val) => setState(() => _volumeBoostPercent = val),
              onChangeEnd: (val) {
                _persistDouble(AudioEffectsPrefKeys.volumeBoostPercent, val);
                debugPrint(
                  '[AudioEffectsDialog] Volume boost set: ${val.round()}%',
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSpeedPitchSection(
    BuildContext context,
    EqualizerState eqState,
    EqualizerNotifier eqNotifier,
    int semitones,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isModified = eqState.playbackSpeed != 1.0 || semitones != 0;

    return _buildSectionCard(
      context,
      icon: Icons.speed_rounded,
      title: '变速 / 变调 (Speed & Pitch)',
      subtitle: '独立调节播放倍率与音高半音',
      trailing: TextButton.icon(
        onPressed: isModified
            ? () {
                eqNotifier.setPlaybackSpeed(1.0);
                eqNotifier.setPitchShift(1.0);
              }
            : null,
        icon: const Icon(Icons.restore_rounded, size: 16),
        label: const Text('恢复默认'),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '播放速度',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              _buildValueBadge(
                context,
                '${eqState.playbackSpeed.toStringAsFixed(2)}x',
                highlight: eqState.playbackSpeed != 1.0,
              ),
            ],
          ),
          Slider(
            value: eqState.playbackSpeed.clamp(0.5, 2.0),
            min: 0.5,
            max: 2.0,
            divisions: 30,
            onChanged: (val) => eqNotifier.setPlaybackSpeed(val),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _quickSpeeds.map((speed) {
              final selected = (eqState.playbackSpeed - speed).abs() < 0.01;
              final label = speed == speed.roundToDouble()
                  ? '${speed.toStringAsFixed(1)}x'
                  : '${speed}x';
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                visualDensity: VisualDensity.compact,
                selectedColor: cs.primaryContainer,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? cs.onPrimaryContainer : cs.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                onSelected: (isSelected) {
                  if (isSelected) {
                    eqNotifier.setPlaybackSpeed(speed);
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '音调偏移 (Pitch)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              _buildValueBadge(
                context,
                '${semitones > 0 ? '+' : ''}$semitones 半音',
                highlight: semitones != 0,
              ),
            ],
          ),
          Slider(
            value: semitones.toDouble(),
            min: -6.0,
            max: 6.0,
            divisions: 12,
            onChanged: (val) {
              final ratio = _semitonesToRatio(val.round());
              eqNotifier.setPitchShift(ratio);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackEngineSection(
    BuildContext context,
    int crossfadeSeconds,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return _buildSectionCard(
      context,
      icon: Icons.high_quality_rounded,
      title: '播放过渡与高音质偏好',
      subtitle: '无缝切换、交叉淡入淡出及音频输出偏好',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              '无缝播放 (Gapless Playback)',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            subtitle: Text(
              '消除现场专辑与概念唱片曲目间的静音间隙',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            value: _gaplessEnabled,
            onChanged: (val) {
              setState(() => _gaplessEnabled = val);
              _persistBool(AudioEffectsPrefKeys.gaplessEnabled, val);
              debugPrint('[AudioEffectsDialog] Gapless playback: $val');
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '交叉淡入淡出 (Crossfade)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              _buildValueBadge(
                context,
                crossfadeSeconds == 0 ? '关闭' : '${crossfadeSeconds}s',
                highlight: crossfadeSeconds > 0,
              ),
            ],
          ),
          Slider(
            value: crossfadeSeconds.toDouble(),
            min: 0.0,
            max: 12.0,
            divisions: 12,
            onChanged: (val) async {
              final secs = val.round();
              final audioService = _safeAudioService(context);
              await ref
                  .read(userPreferencesProvider.notifier)
                  .setCrossfadeDuration(secs);
              await audioService?.applyCrossfadeEffect(Duration(seconds: secs));
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              '独占音频 / 高音质偏好',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            subtitle: Text(
              '优先选择高码率音轨并请求系统低延迟直通输出',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            value: _exclusiveAudio,
            onChanged: _setExclusiveAudio,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => _resetAll(context),
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('全部重置'),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('完成'),
          ),
        ],
      ),
    );
  }
}
