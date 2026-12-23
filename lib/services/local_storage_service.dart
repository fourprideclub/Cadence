import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session_config.dart';
import '../models/session_record.dart';

class LocalStorageService {
  LocalStorageService({SharedPreferences? preferences})
      : this._(preferences);

  LocalStorageService._(this._preferences);

  static const String _onboardingKey = 'onboarding_completed';
  static const String _configKey = 'session_config';
  static const String _sessionsKey = 'session_records';

  final SharedPreferences? _preferences;

  /// Initializes the plugin-backed store for production use.
  static Future<LocalStorageService> initialize({
    SharedPreferences? preferences,
  }) async {
    return LocalStorageService(
      preferences: preferences ?? await SharedPreferences.getInstance(),
    );
  }

  SharedPreferences get _store {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError(
        'Call LocalStorageService.initialize() before using storage.',
      );
    }
    return preferences;
  }

  bool hasCompletedOnboarding() =>
      _store.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _store.setBool(_onboardingKey, value);
  }

  SessionConfig loadConfig() {
    final encoded = _store.getString(_configKey);
    if (encoded == null) return const SessionConfig();

    try {
      return SessionConfig.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );
    } on FormatException {
      return const SessionConfig();
    } on TypeError {
      return const SessionConfig();
    }
  }

  Future<void> saveConfig(SessionConfig config) async {
    await _store.setString(_configKey, jsonEncode(config.toJson()));
  }

  List<SessionRecord> loadSessions() {
    final encoded = _store.getString(_sessionsKey);
    if (encoded == null) return [];

    try {
      final decoded = jsonDecode(encoded) as List<dynamic>;
      final records = decoded
          .map((item) =>
              SessionRecord.fromJson(item as Map<String, dynamic>))
          .toList();
      records.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      return records;
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> saveSession(SessionRecord record) async {
    final records = loadSessions()
      ..removeWhere((existing) => existing.id == record.id)
      ..add(record)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    await _store.setString(
      _sessionsKey,
      jsonEncode(records.map((session) => session.toJson()).toList()),
    );
  }

  int getCurrentStreak() {
    final dates = _sessionDays();
    if (dates.isEmpty) return 0;

    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    var cursor = dates.contains(today) ? today : yesterday;
    if (!dates.contains(cursor)) return 0;

    var streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int getBestStreak() {
    final dates = _sessionDays().toList()..sort();
    var best = 0;
    var current = 0;
    DateTime? previous;

    for (final date in dates) {
        if (previous != null &&
          date.isAtSameMomentAs(previous.add(const Duration(days: 1)))) {
        current++;
      } else {
        current = 1;
      }
      if (current > best) best = current;
      previous = date;
    }
    return best;
  }

  int getTotalSessions() => loadSessions().length;

  int getTotalMinutes() =>
      loadSessions().fold<int>(0, (total, session) => total + session.durationSeconds) ~/
      60;

  double getAverageSmoothness() {
    final sessions = loadSessions();
    if (sessions.isEmpty) return 0;
    final total = sessions.fold<double>(
      0,
      (sum, session) => sum + session.smoothnessScore,
    );
    return total / sessions.length;
  }

  Future<void> deleteAllData({bool resetOnboarding = false}) async {
    await _store.remove(_sessionsKey);
    await _store.remove(_configKey);
    if (resetOnboarding) await _store.remove(_onboardingKey);
  }

  Set<DateTime> _sessionDays() => loadSessions()
      .map((session) => _dateOnly(session.completedAt.toLocal()))
      .toSet();

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
}