import 'dart:math' as math;

import '../models/breath_metrics.dart';

class BreathAnalyzer {
  BreathAnalyzer({this.maxTraceSamples = 900});

  final int maxTraceSamples;
  final List<double> _trace = [];
  BreathMetrics _metrics = const BreathMetrics.initial();
  int? _previousTimestampMs;
  double? _previousFilteredValue;
  double _smoothedSlope = 0;
  int _direction = 0;
  int? _phaseStartMs;
  int? _lastInhaleDurationMs;
  int? _lastExhaleDurationMs;
  double? _breathingRate;
  double? _pulseRate;
  double? _rmssd;
  double? _baevskyStressIndex;
  String? _framingHint;

  BreathMetrics get currentMetrics => _metrics;

  BreathMetrics addTraceSample(double value, {required int timestampMs}) {
    if (!value.isFinite || timestampMs < 0) return _metrics;

    _trace.add(value);
    if (_trace.length > maxTraceSamples) _trace.removeAt(0);
    final filteredTrace = _detrendTrace();
    final filteredValue = filteredTrace.last;

    final previousTimestampMs = _previousTimestampMs;
    final previousFilteredValue = _previousFilteredValue;
    if (previousFilteredValue != null && previousTimestampMs != null) {
      final deltaMs = timestampMs - previousTimestampMs;
      if (deltaMs > 0) {
        final slope = filteredValue - previousFilteredValue;
        _smoothedSlope = _smoothedSlope * 0.7 + slope * 0.3;
        _updatePhase(_smoothedSlope, timestampMs, _traceRange(filteredTrace));
      }
    }
    _previousFilteredValue = filteredValue;
    _previousTimestampMs = timestampMs;

    final range = _traceRange(filteredTrace);
    _metrics = BreathMetrics(
      currentAmplitude: range,
      recentTrace: List<double>.unmodifiable(filteredTrace),
      exhaleInhaleRatio: _phaseRatio,
      smoothnessScore: _calculateSmoothness(filteredTrace),
      breathingRate: _breathingRate,
      pulseRate: _pulseRate,
      rmssd: _rmssd,
      baevskyStressIndex: _baevskyStressIndex,
      isHrvCalibrated: _rmssd != null && _rmssd! > 0,
      isInhaling: _direction > 0,
      framingHint: _framingHint,
    );
    return _metrics;
  }

  BreathMetrics updateVitals({
    double? breathingRate,
    double? pulseRate,
    double? rmssd,
    double? baevskyStressIndex,
    String? framingHint,
  }) {
    _breathingRate = breathingRate;
    _pulseRate = pulseRate;
    _rmssd = rmssd;
    _baevskyStressIndex = baevskyStressIndex;
    _framingHint = framingHint;
    _metrics = BreathMetrics(
      currentAmplitude: _metrics.currentAmplitude,
      recentTrace: _metrics.recentTrace,
      exhaleInhaleRatio: _metrics.exhaleInhaleRatio,
      smoothnessScore: _metrics.smoothnessScore,
      breathingRate: breathingRate,
      pulseRate: pulseRate,
      rmssd: rmssd,
      baevskyStressIndex: baevskyStressIndex,
      framingHint: framingHint,
      isHrvCalibrated: rmssd != null && rmssd > 0,
      isInhaling: _metrics.isInhaling,
    );
    return _metrics;
  }

  void reset() {
    resetBreathingSignal();
    _previousTimestampMs = null;
    _breathingRate = null;
    _pulseRate = null;
    _rmssd = null;
    _baevskyStressIndex = null;
    _framingHint = null;
    _metrics = const BreathMetrics.initial();
  }

  void resetBreathingSignal() {
    _trace.clear();
    _previousTimestampMs = null;
    _previousFilteredValue = null;
    _smoothedSlope = 0;
    _direction = 0;
    _phaseStartMs = null;
    _lastInhaleDurationMs = null;
    _lastExhaleDurationMs = null;
    _metrics = BreathMetrics(
      currentAmplitude: 0,
      recentTrace: const [],
      exhaleInhaleRatio: 1,
      smoothnessScore: 100,
      breathingRate: _breathingRate,
      pulseRate: _pulseRate,
      rmssd: _rmssd,
      baevskyStressIndex: _baevskyStressIndex,
      isHrvCalibrated: _rmssd != null && _rmssd! > 0,
      isInhaling: false,
      framingHint: _framingHint,
    );
  }

  double get _phaseRatio {
    final inhale = _lastInhaleDurationMs;
    final exhale = _lastExhaleDurationMs;
    if (inhale == null || exhale == null || inhale <= 0) return 1;
    return (exhale / inhale).clamp(0.5, 3.0).toDouble();
  }

  void _updatePhase(double slope, int timestampMs, double range) {
    final threshold = math.max(range * 0.001, 0.00001);
    final nextDirection = slope > threshold
        ? 1
        : slope < -threshold
            ? -1
            : 0;
    if (nextDirection == 0) return;

    if (_direction == 0) {
      _direction = nextDirection;
      _phaseStartMs = timestampMs;
      return;
    }
    if (nextDirection == _direction) return;

    final phaseStartMs = _phaseStartMs;
    if (phaseStartMs != null && timestampMs > phaseStartMs) {
      final duration = timestampMs - phaseStartMs;
      if (_direction > 0) {
        _lastInhaleDurationMs = duration;
      } else {
        _lastExhaleDurationMs = duration;
      }
    }
    _direction = nextDirection;
    _phaseStartMs = timestampMs;
  }

  List<double> _detrendTrace() {
    if (_trace.length < 3) return List<double>.of(_trace);

    final count = _trace.length;
    final meanX = (count - 1) / 2;
    final meanY = _trace.reduce((a, b) => a + b) / count;
    var covariance = 0.0;
    var varianceX = 0.0;
    for (var index = 0; index < count; index++) {
      final centeredX = index - meanX;
      covariance += centeredX * (_trace[index] - meanY);
      varianceX += centeredX * centeredX;
    }
    final slope = varianceX == 0 ? 0.0 : covariance / varianceX;
    return [
      for (var index = 0; index < count; index++)
        _trace[index] - (meanY + slope * (index - meanX)),
    ];
  }

  double _traceRange(List<double> trace) {
    if (trace.isEmpty) return 0;
    return trace.reduce(math.max) - trace.reduce(math.min);
  }

  double _calculateSmoothness(List<double> trace) {
    if (trace.length < 3) return 100;
    final range = _traceRange(trace);
    if (range <= 0) return 100;

    var squaredSecondDifference = 0.0;
    for (var index = 2; index < trace.length; index++) {
      final secondDifference =
          trace[index] - 2 * trace[index - 1] + trace[index - 2];
      squaredSecondDifference += secondDifference * secondDifference;
    }
    final rmsCurvature =
        math.sqrt(squaredSecondDifference / (trace.length - 2));
    final normalizedCurvature = rmsCurvature / range;
    return (100 * math.exp(-8 * normalizedCurvature))
        .clamp(0.0, 100.0)
        .toDouble();
  }
}