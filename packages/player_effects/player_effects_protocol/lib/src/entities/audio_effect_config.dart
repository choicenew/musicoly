import 'package:flutter/foundation.dart';

@immutable
class AudioEffectConfigEntity {
  final bool isEnabled;
  final String eqPreset;
  final List<double> eqBandGains;
  final double bassBoost;
  final double playbackSpeed;
  final double pitchShift;
  final String reverbPreset;
  final bool replayGainEnabled;
  final String replayGainMode;
  final double replayGainPreampDb;
  final double crossfadeDurationSeconds;
  final bool gaplessPlayback;

  const AudioEffectConfigEntity({
    this.isEnabled = false,
    this.eqPreset = 'Flat',
    this.eqBandGains = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    this.bassBoost = 0.0,
    this.playbackSpeed = 1.0,
    this.pitchShift = 1.0,
    this.reverbPreset = 'None',
    this.replayGainEnabled = false,
    this.replayGainMode = 'Track',
    this.replayGainPreampDb = 0.0,
    this.crossfadeDurationSeconds = 0.0,
    this.gaplessPlayback = true,
  });

  AudioEffectConfigEntity copyWith({
    bool? isEnabled,
    String? eqPreset,
    List<double>? eqBandGains,
    double? bassBoost,
    double? playbackSpeed,
    double? pitchShift,
    String? reverbPreset,
    bool? replayGainEnabled,
    String? replayGainMode,
    double? replayGainPreampDb,
    double? crossfadeDurationSeconds,
    bool? gaplessPlayback,
  }) {
    return AudioEffectConfigEntity(
      isEnabled: isEnabled ?? this.isEnabled,
      eqPreset: eqPreset ?? this.eqPreset,
      eqBandGains: eqBandGains ?? this.eqBandGains,
      bassBoost: bassBoost ?? this.bassBoost,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      pitchShift: pitchShift ?? this.pitchShift,
      reverbPreset: reverbPreset ?? this.reverbPreset,
      replayGainEnabled: replayGainEnabled ?? this.replayGainEnabled,
      replayGainMode: replayGainMode ?? this.replayGainMode,
      replayGainPreampDb: replayGainPreampDb ?? this.replayGainPreampDb,
      crossfadeDurationSeconds:
          crossfadeDurationSeconds ?? this.crossfadeDurationSeconds,
      gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
    );
  }
}
