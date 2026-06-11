import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

class HapticService {
  Future<void> beat({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
    if (!await _canVibrate()) return;
    await Vibration.vibrate(duration: 18, amplitude: 80);
  }

  Future<void> countdown({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
    if (!await _canVibrate()) return;
    await Vibration.vibrate(duration: 70, amplitude: 145);
  }

  Future<void> ready({required bool enabled}) async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
    if (!await _canVibrate()) return;
    await Vibration.vibrate(
      pattern: [0, 120, 70, 180],
      intensities: [180, 255],
    );
  }

  Future<bool> _canVibrate() async {
    return await Vibration.hasVibrator();
  }
}
