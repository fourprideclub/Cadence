import 'dart:math' as math;

import '../models/breath_metrics.dart';

class BreathAnalyzer {
  BreathAnalyzer({this.maxTraceSamples = 120});

  final int maxTraceSamples;
  final List<double> _trace = [];
  BreathMetrics _metrics = const BreathMetrics.initial();
  int? _previousTimestampMs;
  double? _previousValue;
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

    final previousValue = _previousValue;
    final previousTimestampMs = _previousTimestampMs;
    if (previousValue != null && previousTimestampMs != null) {
      final deltaMs = timestampMs - previousTimestampMs;
      if (deltaMs > 0) {
        final slope = value - previousValue;
        _smoothedSlope = _smoothedSlope * 0.7 + slope * 0.3;
        _updatePhase(_smoothedSlope, timestampMs);
      }
    }
    _previousValue = value;
    _previousTimestampMs = timestampMs;

    final range = _trace.isEmpty
        ? 0.0
        : _trace.reduce(math.max) - _trace.reduce(math.min);
    _metrics = BreathMetrics(
      currentAmplitude: range,
      recentTrace: List<double>.unmodifiable(_trace),
      exhaleInhaleRatio: _phaseRatio,
      smoothnessScore: _calculateSmoothness(),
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
    _trace.clear();
    _metrics = const BreathMetrics.initial();
    _previousTimestampMs = null;
    _previousValue = null;
    _smoothedSlope = 0;
    _direction = 0;
    _phaseStartMs = null;
    _lastInhaleDurationMs = null;
    _lastExhaleDurationMs = null;
    _breathingRate = null;
    _pulseRate = null;
    _rmssd = null;
    _baevskyStressIndex = null;
    _framingHint = null;
  }

  double get _phaseRatio {
    final inhale = _lastInhaleDurationMs;
    final exhale = _lastExhaleDurationMs;
    if (inhale == null || exhale == null || inhale <= 0) return 1;
    return (exhale / inhale).clamp(0.5, 3.0).toDouble();
  }

  void _updatePhase(double slope, int timestampMs) {
    final range = _trace.reduce(math.max) - _trace.reduce(math.min);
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

  double _calculateSmoothness() {
    if (_trace.length < 3) return 100;
    final range = _trace.reduce(math.max) - _trace.reduce(math.min);
    if (range <= 0) return 100;

    var squaredSecondDifference = 0.0;
    for (var index = 2; index < _trace.length; index++) {
      final secondDifference =
          _trace[index] - 2 * _trace[index - 1] + _trace[index - 2];
      squaredSecondDifference += secondDifference * secondDifference;
    }
    final rmsCurvature =
        math.sqrt(squaredSecondDifference / (_trace.length - 2));
    final normalizedCurvature = rmsCurvature / range;
    return (100 * math.exp(-8 * normalizedCurvature))
        .clamp(0.0, 100.0)
        .toDouble();
  }
}