class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.completedAt,
    required this.durationSeconds,
    required this.patternName,
    required this.avgExhaleInhaleRatio,
    required this.smoothnessScore,
    this.startBreathingRate,
    this.endBreathingRate,
    this.hrvRmssdDelta,
  });

  final String id;
  final DateTime completedAt;
  final int durationSeconds;
  final String patternName;
  final double avgExhaleInhaleRatio;
  final double smoothnessScore;
  final double? startBreathingRate;
  final double? endBreathingRate;
  final double? hrvRmssdDelta;

  Map<String, Object?> toJson() => {
        'id': id,
        'completedAt': completedAt.toIso8601String(),
        'durationSeconds': durationSeconds,
        'patternName': patternName,
        'avgExhaleInhaleRatio': avgExhaleInhaleRatio,
        'smoothnessScore': smoothnessScore,
        'startBreathingRate': startBreathingRate,
        'endBreathingRate': endBreathingRate,
        'hrvRmssdDelta': hrvRmssdDelta,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) {
    return SessionRecord(
      id: json['id'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      patternName: json['patternName'] as String,
      avgExhaleInhaleRatio:
          (json['avgExhaleInhaleRatio'] as num).toDouble(),
      smoothnessScore: (json['smoothnessScore'] as num).toDouble(),
      startBreathingRate: (json['startBreathingRate'] as num?)?.toDouble(),
      endBreathingRate: (json['endBreathingRate'] as num?)?.toDouble(),
      hrvRmssdDelta: (json['hrvRmssdDelta'] as num?)?.toDouble(),
    );
  }
}