enum BreathPattern { downshift46, coherent55, box4444, adaptive }

extension BreathPatternDetails on BreathPattern {
  String get displayName => switch (this) {
        BreathPattern.downshift46 => 'Downshift 4-6',
        BreathPattern.coherent55 => 'Coherent 5-5',
        BreathPattern.box4444 => 'Box 4-4-4-4',
        BreathPattern.adaptive => 'Adaptive',
      };

  String get shortDescription => switch (this) {
        BreathPattern.downshift46 => 'A gentle longer exhale',
        BreathPattern.coherent55 => 'Even, steady breathing',
        BreathPattern.box4444 => 'Even phases with comfortable holds',
        BreathPattern.adaptive => 'A pace that adjusts with your rhythm',
      };

  int get inhaleSeconds => switch (this) {
        BreathPattern.downshift46 => 4,
        BreathPattern.coherent55 => 5,
        BreathPattern.box4444 => 4,
        BreathPattern.adaptive => 4,
      };

  int get holdSeconds => this == BreathPattern.box4444 ? 4 : 0;

  int get exhaleSeconds => switch (this) {
        BreathPattern.downshift46 => 6,
        BreathPattern.coherent55 => 5,
        BreathPattern.box4444 => 4,
        BreathPattern.adaptive => 6,
      };
}

class SessionConfig {
  const SessionConfig({
    this.durationSeconds = 90,
    this.pattern = BreathPattern.downshift46,
    this.eyesClosedAudio = false,
  });

  final int durationSeconds;
  final BreathPattern pattern;
  final bool eyesClosedAudio;

  SessionConfig copyWith({
    int? durationSeconds,
    BreathPattern? pattern,
    bool? eyesClosedAudio,
  }) {
    return SessionConfig(
      durationSeconds: durationSeconds ?? this.durationSeconds,
      pattern: pattern ?? this.pattern,
      eyesClosedAudio: eyesClosedAudio ?? this.eyesClosedAudio,
    );
  }

  Map<String, Object> toJson() => {
        'durationSeconds': durationSeconds,
        'pattern': pattern.name,
        'eyesClosedAudio': eyesClosedAudio,
      };

  factory SessionConfig.fromJson(Map<String, dynamic> json) {
    final patternName = json['pattern'];
    final pattern = BreathPattern.values.firstWhere(
      (candidate) => candidate.name == patternName,
      orElse: () => BreathPattern.downshift46,
    );
    final duration = json['durationSeconds'];

    return SessionConfig(
      durationSeconds: duration is int ? duration : 90,
      pattern: pattern,
      eyesClosedAudio: json['eyesClosedAudio'] is bool
          ? json['eyesClosedAudio'] as bool
          : false,
    );
  }
}