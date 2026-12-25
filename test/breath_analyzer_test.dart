import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:cadence/services/breath_analyzer.dart';

void main() {
  group('BreathAnalyzer', () {
    test('smooth trace scores higher than choppy trace', () {
      final smoothAnalyzer = BreathAnalyzer();
      final choppyAnalyzer = BreathAnalyzer();

      for (var index = 0; index < 120; index++) {
        final smooth = math.sin(2 * math.pi * index / 48);
        final choppy = index.isEven ? 1.0 : -1.0;
        smoothAnalyzer.addTraceSample(smooth, timestampMs: index * 100);
        choppyAnalyzer.addTraceSample(choppy, timestampMs: index * 100);
      }

      expect(
        smoothAnalyzer.currentMetrics.smoothnessScore,
        greaterThan(choppyAnalyzer.currentMetrics.smoothnessScore + 30),
      );
      expect(smoothAnalyzer.currentMetrics.smoothnessScore, greaterThan(75));
      expect(choppyAnalyzer.currentMetrics.smoothnessScore, lessThan(50));
    });

    test('longer falling phase produces a higher exhale ratio', () {
      final analyzer = BreathAnalyzer();
      const inhaleSamples = 20;
      const exhaleSamples = 40;
      const cycleSamples = inhaleSamples + exhaleSamples;

      for (var index = 0; index < cycleSamples * 4; index++) {
        final cyclePosition = index % cycleSamples;
        final value = cyclePosition < inhaleSamples
            ? cyclePosition / inhaleSamples
            : 1 - (cyclePosition - inhaleSamples) / exhaleSamples;
        analyzer.addTraceSample(value, timestampMs: index * 100);
      }

      expect(analyzer.currentMetrics.exhaleInhaleRatio, greaterThan(1.2));
    });

    test('HRV is calibrated only for a positive RMSSD', () {
      final analyzer = BreathAnalyzer();

      expect(analyzer.updateVitals(rmssd: null).isHrvCalibrated, isFalse);
      expect(analyzer.updateVitals(rmssd: 0).isHrvCalibrated, isFalse);
      expect(analyzer.updateVitals(rmssd: 24).isHrvCalibrated, isTrue);
    });

    test('reset clears the trace and metrics', () {
      final analyzer = BreathAnalyzer();
      analyzer.addTraceSample(0.5, timestampMs: 100);
      analyzer.updateVitals(breathingRate: 12, rmssd: 20);

      analyzer.reset();

      expect(analyzer.currentMetrics.recentTrace, isEmpty);
      expect(analyzer.currentMetrics.currentAmplitude, 0);
      expect(analyzer.currentMetrics.breathingRate, isNull);
      expect(analyzer.currentMetrics.isHrvCalibrated, isFalse);
    });

    test('keeps a rolling 900-sample window for multi-cycle traces', () {
      final analyzer = BreathAnalyzer();

      for (var index = 0; index < 1200; index++) {
        analyzer.addTraceSample(
          math.sin(2 * math.pi * index / 120),
          timestampMs: index * 33,
        );
      }

      expect(analyzer.currentMetrics.recentTrace, hasLength(900));
      expect(analyzer.currentMetrics.recentTrace.reduce(math.min), lessThan(-0.95));
      expect(analyzer.currentMetrics.recentTrace.reduce(math.max), greaterThan(0.95));
    });

    test('detrending removes a cumulative ramp while preserving cycles', () {
      final analyzer = BreathAnalyzer();

      for (var index = 0; index < 900; index++) {
        analyzer.addTraceSample(
          index / 900 + math.sin(2 * math.pi * index / 120),
          timestampMs: index * 33,
        );
      }

      final trace = analyzer.currentMetrics.recentTrace;
      expect(trace.reduce(math.min), lessThan(-0.95));
      expect(trace.reduce(math.max), greaterThan(0.95));
      final endPointDifference = trace.last - trace.first;
      expect(endPointDifference, lessThan(0.5));
      expect(endPointDifference, greaterThan(-0.5));
    });

    test('resetBreathingSignal clears trace and phase', () {
      final analyzer = BreathAnalyzer();
      analyzer.updateVitals(pulseRate: 72, rmssd: 18);

      for (var index = 0; index < 20; index++) {
        analyzer.addTraceSample(index.toDouble(), timestampMs: index * 100);
      }
      analyzer.resetBreathingSignal();

      expect(analyzer.currentMetrics.recentTrace, isEmpty);
      expect(analyzer.currentMetrics.isInhaling, isFalse);
      expect(analyzer.currentMetrics.exhaleInhaleRatio, 1);
      expect(analyzer.currentMetrics.pulseRate, 72);
      expect(analyzer.currentMetrics.isHrvCalibrated, isTrue);
    });
  });
}