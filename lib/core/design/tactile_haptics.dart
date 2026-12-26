import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Semantic haptic feedback engine inspired by iOS CoreHaptics.
///
/// Maps high-level musical & mechanical interactions to tuned platform
/// feedback primitives while remaining safe on desktop platforms.
class TactileHaptics {
  const TactileHaptics._();

  static bool get _supportsHaptics {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  /// Fine mechanical tick (like scrolling a dial or scrubbing lyrics).
  static Future<void> tick() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.selectionClick();
  }

  /// Subtle detent when snapping between tabs, cards, or templates.
  static Future<void> detent() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.lightImpact();
  }

  /// Crisp button press feel for primary tactile controls.
  static Future<void> press() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.mediumImpact();
  }

  /// Deep weighted thud (like lowering a tonearm onto a vinyl record).
  static Future<void> vinylDrop() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 55));
    await HapticFeedback.lightImpact();
  }

  /// Double-pulse stamp confirmation (like saving/exporting a receipt).
  static Future<void> stamp() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 45));
    await HapticFeedback.selectionClick();
  }

  /// Celebratory triple-tap pulse for completed viral card export.
  static Future<void> success() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await HapticFeedback.mediumImpact();
  }

  /// Quick double vibration for invalid action.
  static Future<void> error() async {
    if (!_supportsHaptics) return;
    await HapticFeedback.vibrate();
  }
}
