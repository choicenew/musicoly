import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';

class AestheticNotifier extends StateNotifier<AestheticTokens> {
  AestheticNotifier() : super(AestheticTokens.forPreset(AestheticPreset.macOSGlass));

  void updatePreset(AestheticPreset newPreset) {
    state = AestheticTokens.forPreset(newPreset, primaryColor: state.primaryColor);
  }

  void updatePrimaryColor(Color newPrimary) {
    state = AestheticTokens.forPreset(state.preset, primaryColor: newPrimary);
  }
}

final aestheticTokensProvider =
    StateNotifierProvider<AestheticNotifier, AestheticTokens>((ref) {
  return AestheticNotifier();
});
