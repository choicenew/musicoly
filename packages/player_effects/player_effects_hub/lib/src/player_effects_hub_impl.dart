import 'package:player_effects_driver/src/equalizer_dsp_driver.dart';

class PlayerEffectsHubImpl {
  final EqualizerDspDriver dspDriver = EqualizerDspDriver();

  void registerDriver(dynamic driver) {}

  static const Map<String, List<double>> presets = {
    'Flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    'Rock': [4.0, 3.0, -1.5, -2.5, 1.0, 3.0, 4.0, 4.5, 5.0, 5.5],
    'Pop': [-1.5, 0, 2.5, 4.0, 2.0, -1.0, -2.0, -1.0, 1.0, 2.0],
    'Jazz': [3.0, 2.0, 1.0, 2.0, -2.0, -2.0, 0, 1.0, 2.0, 3.0],
    'Classical': [4.5, 3.5, 2.5, 1.5, -1.5, -1.5, 0, 2.5, 3.5, 4.0],
    'Bass Boost': [6.0, 5.0, 4.0, 1.0, -1.0, 0, 2.0, 3.0, 4.0, 5.0],
    'Vocal': [-2.0, -3.0, -1.0, 2.0, 5.0, 5.0, 3.0, 1.0, -1.0, -2.0],
  };

  void applyPreset(String presetName) {
    final gains = presets[presetName];
    if (gains != null) {
      for (int i = 0; i < gains.length; i++) {
        dspDriver.setBandGain(i, gains[i]);
      }
    }
  }

  void setCustomBand(int index, double gain) {
    dspDriver.setBandGain(index, gain);
  }

  void setBassBoost(double boost) {
    dspDriver.setBassBoost(boost);
  }

  void setSpatialAudio(double reverb) {
    dspDriver.setSpatialAudio(reverb);
  }

  void setPlaybackSpeed(double speed) {
    dspDriver.setPlaybackSpeed(speed);
  }

  void setPitchShift(double pitch) {
    dspDriver.setPitchShift(pitch);
  }

  void setReplayGain(bool enabled, {String mode = 'Track', double preampDb = 0.0}) {
    dspDriver.setReplayGain(enabled, mode: mode, preampDb: preampDb);
  }

  void setCrossfadeDuration(double seconds) {
    dspDriver.setCrossfadeDuration(seconds);
  }

  void setGaplessPlayback(bool enabled) {
    dspDriver.setGaplessPlayback(enabled);
  }
}
