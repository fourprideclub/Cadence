import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cadence/models/session_config.dart';
import 'package:cadence/models/session_record.dart';
import 'package:cadence/services/local_storage_service.dart';

void main() {
  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await LocalStorageService.initialize();
  });

  test('onboarding flag defaults to false and persists true', () async {
    expect(storage.hasCompletedOnboarding(), isFalse);

    await storage.setOnboardingCompleted(true);

    expect(storage.hasCompletedOnboarding(), isTrue);
  });

  test('session configuration saves and reloads', () async {
    const config = SessionConfig(
      durationSeconds: 300,
      pattern: BreathPattern.box4444,
      eyesClosedAudio: true,
    );

    await storage.saveConfig(config);

    final loaded = storage.loadConfig();
    expect(loaded.durationSeconds, 300);
    expect(loaded.pattern, BreathPattern.box4444);
    expect(loaded.eyesClosedAudio, isTrue);
  });

  test('session summaries aggregate across consecutive days', () async {
    final now = DateTime.now();
    await storage.saveSession(_session('today', now, 120, 80));
    await storage.saveSession(
      _session('yesterday', now.subtract(const Duration(days: 1)), 300, 90),
    );
    await storage.saveSession(
      _session('two-days-back', now.subtract(const Duration(days: 2)), 180, 70),
    );

    expect(storage.getCurrentStreak(), 3);
    expect(storage.getBestStreak(), 3);
    expect(storage.getTotalSessions(), 3);
    expect(storage.getTotalMinutes(), 10);
    expect(storage.getAverageSmoothness(), 80);
    expect(storage.loadSessions().first.id, 'today');
  });

  test('deleteAllData clears records and configuration', () async {
    await storage.saveSession(_session('one', DateTime.now(), 120, 80));
    await storage.saveConfig(const SessionConfig(durationSeconds: 300));

    await storage.deleteAllData();

    expect(storage.loadSessions(), isEmpty);
    expect(storage.getTotalSessions(), 0);
    expect(storage.loadConfig().durationSeconds, 90);
  });
}

SessionRecord _session(
  String id,
  DateTime completedAt,
  int durationSeconds,
  double smoothness,
) {
  return SessionRecord(
    id: id,
    completedAt: completedAt,
    durationSeconds: durationSeconds,
    patternName: 'Downshift 4-6',
    avgExhaleInhaleRatio: 1.5,
    smoothnessScore: smoothness,
  );
}