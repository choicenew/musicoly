import 'package:flutter/foundation.dart';
import 'package:player_effects_protocol/player_effects_protocol.dart';

class EqualizerDspDriver implements AudioEffectDriver {
  final List<double> _bandGains = List.filled(10, 0.0); // 10 bands: 32Hz to 16kHz
  double _bassBoostGain = 0.0;
  double _spatialAudioReverb = 0.0;
  bool _vocalRemoverActive = false;
  double _playbackSpeed = 1.0;
  double _pitchShift = 1.0;
  bool _replayGainEnabled = false;
  String _replayGainMode = 'Track';
  double _replayGainPreampDb = 0.0;
  double _crossfadeDurationSeconds = 0.0;
  bool _gaplessPlayback = true;

  @override
  String get effectId => 'equalizer_dsp';

  @override
  String get effectName => 'Professional 10-Band Equalizer & Spatial Audio DSP Driver';

  void setBandGain(int bandIndex, double gainDb) {
    if (bandIndex >= 0 && bandIndex < 10) {
      _bandGains[bandIndex] = gainDb.clamp(-15.0, 15.0);
      debugPrint('DSP 10-Band EQ band $bandIndex set to ${_bandGains[bandIndex]} dB');
    }
  }

  void setBassBoost(double boost) {
    _bassBoostGain = boost.clamp(0.0, 20.0);
    debugPrint('DSP Bass Boost set to: $_bassBoostGain dB');
  }

  void setSpatialAudio(double reverb) {
    _spatialAudioReverb = reverb.clamp(0.0, 1.0);
    debugPrint('DSP 3D Spatial Audio Reverb set to: $_spatialAudioReverb');
  }

  void setVocalRemover(bool active) {
    _vocalRemoverActive = active;
    debugPrint('DSP AI Vocal Remover active: $_vocalRemoverActive');
  }

  void setPlaybackSpeed(double speed) {
    _playbackSpeed = speed.clamp(0.5, 3.0);
    debugPrint('DSP Playback Speed set to: ${_playbackSpeed.toStringAsFixed(2)}x');
  }

  void setPitchShift(double pitch) {
    _pitchShift = pitch.clamp(0.5, 3.0);
    debugPrint('DSP Pitch Shift set to: ${_pitchShift.toStringAsFixed(2)}x');
  }

  void setReplayGain(bool enabled, {String mode = 'Track', double preampDb = 0.0}) {
    _replayGainEnabled = enabled;
    _replayGainMode = mode;
    _replayGainPreampDb = preampDb.clamp(-6.0, 6.0);
    debugPrint(
      'DSP ReplayGain: enabled=$_replayGainEnabled, mode=$_replayGainMode, preamp=${_replayGainPreampDb.toStringAsFixed(1)} dB',
    );
  }

  void setCrossfadeDuration(double seconds) {
    _crossfadeDurationSeconds = seconds.clamp(0.0, 12.0);
    debugPrint('DSP Crossfade Duration set to: ${_crossfadeDurationSeconds.toStringAsFixed(1)}s');
  }

  void setGaplessPlayback(bool enabled) {
    _gaplessPlayback = enabled;
    debugPrint('DSP Gapless Playback: $_gaplessPlayback');
  }

  @override
  Future<void> applyConfig(AudioEffectConfigEntity config) async {
    for (int i = 0; i < config.eqBandGains.length && i < 10; i++) {
      setBandGain(i, config.eqBandGains[i]);
    }
    setBassBoost(config.bassBoost);
    setPlaybackSpeed(config.playbackSpeed);
    setPitchShift(config.pitchShift);
    setReplayGain(
      config.replayGainEnabled,
      mode: config.replayGainMode,
      preampDb: config.replayGainPreampDb,
    );
    setCrossfadeDuration(config.crossfadeDurationSeconds);
    setGaplessPlayback(config.gaplessPlayback);
    debugPrint('Applied full DSP audio effect config successfully.');
  }

  List<double> get bandGains => List.unmodifiable(_bandGains);
  double get bassBoostGain => _bassBoostGain;
  double get spatialAudioReverb => _spatialAudioReverb;
  bool get vocalRemoverActive => _vocalRemoverActive;
  double get playbackSpeed => _playbackSpeed;
  double get pitchShift => _pitchShift;
  bool get replayGainEnabled => _replayGainEnabled;
  String get replayGainMode => _replayGainMode;
  double get replayGainPreampDb => _replayGainPreampDb;
  double get crossfadeDurationSeconds => _crossfadeDurationSeconds;
  bool get gaplessPlayback => _gaplessPlayback;
}
