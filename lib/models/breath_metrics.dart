class BreathMetrics {
  const BreathMetrics({
    required this.currentAmplitude,
    required this.recentTrace,
    required this.exhaleInhaleRatio,
    required this.smoothnessScore,
    this.breathingRate,
    this.pulseRate,
    this.rmssd,
    this.baevskyStressIndex,
    this.isHrvCalibrated = false,
    this.isInhaling = false,
    this.framingHint,
  });

  const BreathMetrics.initial()
      : currentAmplitude = 0,
        recentTrace = const [],
        exhaleInhaleRatio = 1,
        smoothnessScore = 100,
        breathingRate = null,
        pulseRate = null,
        rmssd = null,
        baevskyStressIndex = null,
        isHrvCalibrated = false,
        isInhaling = false,
        framingHint = null;

  final double currentAmplitude;
  final List<double> recentTrace;
  final double exhaleInhaleRatio;
  final double smoothnessScore;
  final double? breathingRate;
  final double? pulseRate;
  final double? rmssd;
  final double? baevskyStressIndex;
  final bool isHrvCalibrated;
  final bool isInhaling;
  final String? framingHint;

  BreathMetrics copyWith({
    double? currentAmplitude,
    List<double>? recentTrace,
    double? exhaleInhaleRatio,
    double? smoothnessScore,
    double? breathingRate,
    double? pulseRate,
    double? rmssd,
    double? baevskyStressIndex,
    bool? isHrvCalibrated,
    bool? isInhaling,
    String? framingHint,
  }) {
    return BreathMetrics(
      currentAmplitude: currentAmplitude ?? this.currentAmplitude,
      recentTrace: recentTrace ?? this.recentTrace,
      exhaleInhaleRatio: exhaleInhaleRatio ?? this.exhaleInhaleRatio,
      smoothnessScore: smoothnessScore ?? this.smoothnessScore,
      breathingRate: breathingRate ?? this.breathingRate,
      pulseRate: pulseRate ?? this.pulseRate,
      rmssd: rmssd ?? this.rmssd,
      baevskyStressIndex: baevskyStressIndex ?? this.baevskyStressIndex,
      isHrvCalibrated: isHrvCalibrated ?? this.isHrvCalibrated,
      isInhaling: isInhaling ?? this.isInhaling,
      framingHint: framingHint ?? this.framingHint,
    );
  }
}