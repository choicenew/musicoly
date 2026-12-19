import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';

class AestheticNotifier extends Notifier<AestheticTokens> {
  @override
  AestheticTokens build() {
    return AestheticTokens.forPreset(AestheticPreset.macOSGlass);
  }

  void updatePreset(AestheticPreset newPreset) {
    state = AestheticTokens.forPreset(newPreset, primaryColor: state.primaryColor);
  }

  void updatePrimaryColor(Color newPrimary) {
    state = AestheticTokens.forPreset(state.preset, primaryColor: newPrimary);
  }

  void applyTokens(AestheticTokens tokens) {
    state = tokens;
  }
}

final aestheticTokensProvider =
    NotifierProvider<AestheticNotifier, AestheticTokens>(AestheticNotifier.new);
