import 'package:flutter/services.dart';

enum OrreryHapticLevel { off, light, full }

/// Centralised haptics. V4 intentionally does not buzz on every keypad digit;
/// callers use light feedback sparingly (tab switch, save, start/complete).
abstract final class OrreryHaptics {
  static OrreryHapticLevel level = OrreryHapticLevel.full;

  static bool get enabled => level != OrreryHapticLevel.off;

  static Future<void> selection() async {
    if (!enabled) return;
    try {
      if (level == OrreryHapticLevel.full) {
        await HapticFeedback.selectionClick();
      } else {
        await HapticFeedback.lightImpact();
      }
    } on Object {
      // Platform channels are unavailable in some test hosts.
    }
  }

  static Future<void> light() async {
    if (!enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } on Object {
      // Ignore missing platform implementation.
    }
  }

  static Future<void> medium() async {
    if (level != OrreryHapticLevel.full) return;
    try {
      await HapticFeedback.mediumImpact();
    } on Object {
      // Ignore missing platform implementation.
    }
  }
}
