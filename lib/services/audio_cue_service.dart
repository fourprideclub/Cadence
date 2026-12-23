import 'package:flutter/services.dart';

class AudioCueService {
  AudioCueService({this.minimumCooldown = const Duration(milliseconds: 2500)});

  final Duration minimumCooldown;
  DateTime? _lastCueAt;
  bool? _lastPhase;
  bool _disposed = false;

  Future<void> onPhaseChange({
    required bool isInhaling,
    required bool enabled,
  }) async {
    if (!enabled || _disposed || _lastPhase == isInhaling) return;
    _lastPhase = isInhaling;
    await _playCue(SystemSoundType.click, HapticFeedback.selectionClick);
  }

  Future<void> onSessionComplete({required bool enabled}) async {
    if (!enabled || _disposed) return;
    await _playCue(SystemSoundType.alert, HapticFeedback.mediumImpact);
  }

  Future<void> _playCue(
    SystemSoundType sound,
    Future<void> Function() haptic,
  ) async {
    final now = DateTime.now();
    final lastCueAt = _lastCueAt;
    if (lastCueAt != null && now.difference(lastCueAt) < minimumCooldown) {
      return;
    }
    _lastCueAt = now;

    try {
      await Future.wait<void>([
        SystemSound.play(sound),
        haptic(),
      ]);
    } catch (_) {
      // Feedback is optional and must not interrupt a session.
    }
  }

  void dispose() {
    _disposed = true;
  }
}