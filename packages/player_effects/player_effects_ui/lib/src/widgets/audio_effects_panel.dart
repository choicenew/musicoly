import 'package:flutter/material.dart';

/// Official Production Audio Effects Panel UI (10-Band EQ, Bass Boost, Speed, Pitch, ReplayGain, Crossfade & Gapless)
class AudioEffectsPanelUI extends StatefulWidget {
  const AudioEffectsPanelUI({super.key});

  @override
  State<AudioEffectsPanelUI> createState() => _AudioEffectsPanelUIState();
}

class _AudioEffectsPanelUIState extends State<AudioEffectsPanelUI> {
  static const Map<String, List<double>> _eqPresets = {
    'Flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    'Rock': [4.0, 3.0, -1.5, -2.5, 1.0, 3.0, 4.0, 4.5, 5.0, 5.5],
    'Pop': [-1.5, 0, 2.5, 4.0, 2.0, -1.0, -2.0, -1.0, 1.0, 2.0],
    'Jazz': [3.0, 2.0, 1.0, 2.0, -2.0, -2.0, 0, 1.0, 2.0, 3.0],
    'Classical': [4.5, 3.5, 2.5, 1.5, -1.5, -1.5, 0, 2.5, 3.5, 4.0],
    'Bass Boost': [6.0, 5.0, 4.0, 1.0, -1.0, 0, 2.0, 3.0, 4.0, 5.0],
    'Vocal': [-2.0, -3.0, -1.0, 2.0, 5.0, 5.0, 3.0, 1.0, -1.0, -2.0],
  };

  bool _isEnabled = true;
  double _bassBoost = 0.4;
  double _playbackSpeed = 1.0;
  double _pitchShift = 1.0;
  String _selectedPreset = 'Flat';
  List<double> _bandLevels = List<double>.from(_eqPresets['Flat']!);
  final List<int> _frequencies = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

  bool _replayGainEnabled = false;
  String _replayGainMode = 'Track';
  double _replayGainPreampDb = 0.0;
  double _crossfadeDurationSeconds = 0.0;
  bool _gaplessPlayback = true;

  void _selectPreset(String presetName) {
    final gains = _eqPresets[presetName];
    if (gains == null) return;
    setState(() {
      _selectedPreset = presetName;
      _bandLevels = List<double>.from(gains);
    });
    debugPrint('AudioEffectsPanelUI: EQ preset selected -> $presetName');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.tune, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    '音频音效控制中枢 (Audio Effects)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Switch(
                value: _isEnabled,
                onChanged: (val) => setState(() => _isEnabled = val),
              ),
            ],
          ),
          const Divider(height: 24),

          if (_isEnabled) ...[
            // 均衡器预设 (10-Band EQ Presets)
            Text(
              '10 段均衡器 (10-Band EQ)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _eqPresets.keys.map((preset) {
                return ChoiceChip(
                  label: Text(preset),
                  selected: _selectedPreset == preset,
                  onSelected: (selected) {
                    if (selected) _selectPreset(preset);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _bandLevels.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: Column(
                      children: [
                        Text(
                          '${_bandLevels[index].toInt()}dB',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Slider(
                              value: _bandLevels[index].clamp(-12.0, 12.0),
                              min: -12.0,
                              max: 12.0,
                              onChanged: (val) {
                                setState(() {
                                  _selectedPreset = 'Custom';
                                  _bandLevels[index] = val;
                                });
                              },
                            ),
                          ),
                        ),
                        Text(
                          _frequencies[index] >= 1000
                              ? '${(_frequencies[index] / 1000).toStringAsFixed(0)}k'
                              : '${_frequencies[index]}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // 重低音增强
            Text(
              '低音增强 (Bass Boost): ${(_bassBoost * 100).toInt()}%',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _bassBoost,
              min: 0.0,
              max: 1.0,
              onChanged: (val) => setState(() => _bassBoost = val),
            ),
            const SizedBox(height: 12),

            // 变速与变调 (0.5x - 3.0x)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('播放速度: ${_playbackSpeed.toStringAsFixed(2)}x', style: theme.textTheme.bodySmall),
                      Slider(
                        value: _playbackSpeed,
                        min: 0.5,
                        max: 3.0,
                        divisions: 25,
                        onChanged: (val) => setState(() => _playbackSpeed = val),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('声调 Pitch: ${_pitchShift.toStringAsFixed(2)}x', style: theme.textTheme.bodySmall),
                      Slider(
                        value: _pitchShift,
                        min: 0.5,
                        max: 3.0,
                        divisions: 25,
                        onChanged: (val) => setState(() => _pitchShift = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // ReplayGain 音量均衡
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ReplayGain 音量均衡',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Switch(
                  value: _replayGainEnabled,
                  onChanged: (val) => setState(() => _replayGainEnabled = val),
                ),
              ],
            ),
            if (_replayGainEnabled) ...[
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Track'),
                    selected: _replayGainMode == 'Track',
                    onSelected: (selected) {
                      if (selected) setState(() => _replayGainMode = 'Track');
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Album'),
                    selected: _replayGainMode == 'Album',
                    onSelected: (selected) {
                      if (selected) setState(() => _replayGainMode = 'Album');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'ReplayGain 前置增益 (Preamp): ${_replayGainPreampDb.toStringAsFixed(1)} dB',
                style: theme.textTheme.bodySmall,
              ),
              Slider(
                value: _replayGainPreampDb,
                min: -6.0,
                max: 6.0,
                divisions: 24,
                onChanged: (val) => setState(() => _replayGainPreampDb = val),
              ),
            ],
            const SizedBox(height: 12),

            // 交叉淡入淡出 (Crossfade)
            Text(
              '交叉淡入淡出 (Crossfade): ${_crossfadeDurationSeconds.toStringAsFixed(1)}s',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _crossfadeDurationSeconds,
              min: 0.0,
              max: 12.0,
              divisions: 24,
              onChanged: (val) => setState(() => _crossfadeDurationSeconds = val),
            ),

            // 无缝播放 (Gapless Playback)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '无缝播放 (Gapless Playback)',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Switch(
                  value: _gaplessPlayback,
                  onChanged: (val) => setState(() => _gaplessPlayback = val),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
