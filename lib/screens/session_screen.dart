import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smartspectra_flutter/smartspectra_flutter.dart';

import '../models/breath_metrics.dart';
import '../models/session_config.dart';
import '../models/session_record.dart';
import '../services/audio_cue_service.dart';
import '../services/breath_analyzer.dart';
import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';
import '../widgets/breath_wave_painter.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.storage,
    required this.config,
  });

  final LocalStorageService storage;
  final SessionConfig config;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  static const String _apiKey =
      String.fromEnvironment('SMARTSPECTRA_API_KEY');

  final SmartSpectra _spectra = SmartSpectra.instance;
  final BreathAnalyzer _analyzer = BreathAnalyzer();
  final AudioCueService _audioCues = AudioCueService();
  StreamSubscription<SmartSpectraMetrics>? _metricsSubscription;
  StreamSubscription<ValidationStatus>? _validationSubscription;
  StreamSubscription<SmartSpectraException>? _errorSubscription;
  StreamSubscription<ProcessingStatus>? _statusSubscription;
  Timer? _countdownTimer;

  BreathMetrics _metrics = const BreathMetrics.initial();
  String? _framingHint;
  String? _sessionError;
  String? _sdkErrorDetails;
  bool _isPrepared = false;
  bool _previewReady = false;
  bool _cameraGranted = false;
  bool _isStarting = false;
  bool _isRunning = false;
  bool _isFinishing = false;
  bool _audioEnabled = false;
  bool _trackingLost = false;
  ProcessingStatus _sdkStatus = ProcessingStatus.idle;
  bool? _previousPhase;
  int _remainingSeconds = 0;
  DateTime? _sessionStartedAt;
  DateTime? _lastTraceReceivedAt;
  double? _startBreathingRate;
  double? _endBreathingRate;
  double? _firstRmssd;
  double? _latestRmssd;
  double _ratioTotal = 0;
  int _ratioSamples = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.config.durationSeconds;
    _audioEnabled = widget.config.eyesClosedAudio;
    _listenToSdk();
    unawaited(_prepareSdk());
  }

  void _listenToSdk() {
    _metricsSubscription = _spectra.metrics.listen(
      _onMetrics,
      onError: _handleSdkFailure,
    );
    _validationSubscription = _spectra.validation.listen(_onValidation);
    _errorSubscription = _spectra.errors.listen(_handleSdkFailure);
    _statusSubscription = _spectra.status.listen(_onSdkStatus);
  }

  SmartSpectraConfig get _smartSpectraConfig => SmartSpectraConfig(
        apiKey: _apiKey,
        metrics: const {
          SmartSpectraMetric.breathing,
          SmartSpectraMetric.cardio,
        },
        enableTelemetry: false,
        previewEnabled: true,
      );

  Future<void> _prepareSdk() async {
    if (_apiKey.trim().isEmpty) {
      _setSessionError(
        'Live camera sessions need SMARTSPECTRA_API_KEY at build time.',
      );
      return;
    }

    try {
      final granted = await _spectra.requestCameraPermission();
      if (!mounted) return;
      if (!granted) {
        setState(() {
          _cameraGranted = false;
          _sessionError =
              'Camera access is off. You can enable it in device settings.';
        });
        return;
      }
      _cameraGranted = true;
      await _spectra.configure(_smartSpectraConfig);
      if (!mounted) return;
      setState(() {
        _isPrepared = true;
        _sessionError = null;
      });
      await _startWhenReady();
    } catch (error) {
      _handleSdkFailure(error);
    }
  }

  void _onPreviewReady() {
    if (!_previewReady && mounted) {
      setState(() => _previewReady = true);
      unawaited(_startWhenReady());
    }
  }

  Future<void> _startWhenReady() async {
    if (!_isPrepared || !_previewReady || !_cameraGranted || _isStarting || _isRunning) {
      return;
    }
    _resetSessionSignalState();
    _isStarting = true;
    try {
      await _spectra.start();
      if (!mounted) return;
      setState(() {
        _isRunning = true;
        _isStarting = false;
        _sessionStartedAt = DateTime.now();
        _sessionError = null;
      });
      _startCountdownTimer();
    } catch (error) {
      _isStarting = false;
      _handleSdkFailure(error);
    }
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isFinishing) {
        timer.cancel();
        return;
      }
      _checkTraceFreshness();
      if (_remainingSeconds <= 1) {
        setState(() => _remainingSeconds = 0);
        unawaited(_finishSession());
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _retrySession() async {
    if (_isStarting || _isFinishing) return;
    setState(() {
      _isStarting = true;
      _sessionError = null;
      _sdkErrorDetails = null;
    });
    try {
      final granted = await _spectra.requestCameraPermission();
      if (!granted) {
        throw StateError('Camera permission was not granted.');
      }
      _cameraGranted = true;
      await _spectra.reset();
      await _spectra.configure(_smartSpectraConfig);
      _resetSessionSignalState();
      await _spectra.start();
      if (!mounted) return;
      setState(() {
        _isPrepared = true;
        _isRunning = true;
        _isStarting = false;
        _sessionStartedAt = DateTime.now();
        _sdkStatus = ProcessingStatus.running;
        _sessionError = null;
        _sdkErrorDetails = null;
      });
      _startCountdownTimer();
    } catch (error) {
      _isStarting = false;
      _handleSdkFailure(error);
    }
  }

  void _onMetrics(SmartSpectraMetrics update) {
    if (!mounted) return;
    if (update.breathingTrace.isNotEmpty) {
      if (_trackingLost) {
        _analyzer.resetBreathingSignal();
        _metrics = _analyzer.currentMetrics;
        _trackingLost = false;
        _framingHint = null;
        _previousPhase = null;
      }
      _lastTraceReceivedAt = DateTime.now();
    }
    for (final sample in update.breathingTrace) {
      _metrics = _analyzer.addTraceSample(
        sample.value,
        timestampMs: sample.timestampUs ~/ 1000,
      );
    }

    final breathingRate = update.breathingRate?.value ?? _metrics.breathingRate;
    if (_startBreathingRate == null && breathingRate != null) {
      _startBreathingRate = breathingRate;
    }
    if (breathingRate != null) _endBreathingRate = breathingRate;

    final hrv = update.hrv;
    final hrvIsReady = hrv != null && hrv.confidence > 0 && hrv.rmssd > 0;
    final rmssd = hrvIsReady ? hrv.rmssd : _metrics.rmssd;
    if (hrvIsReady && rmssd != null) {
      _firstRmssd ??= rmssd;
      _latestRmssd = rmssd;
    }

    _metrics = _analyzer.updateVitals(
      breathingRate: breathingRate,
      pulseRate: update.pulseRate?.value ?? _metrics.pulseRate,
      rmssd: rmssd,
      baevskyStressIndex: hrv?.baevsky ?? _metrics.baevskyStressIndex,
      framingHint: _framingHint,
    );
    if (update.breathingTrace.isNotEmpty) {
      _ratioTotal += _metrics.exhaleInhaleRatio;
      _ratioSamples++;
    }

    final previousPhase = _previousPhase;
    if (!_trackingLost &&
        previousPhase != null &&
        previousPhase != _metrics.isInhaling) {
      unawaited(
        _audioCues.onPhaseChange(
          isInhaling: _metrics.isInhaling,
          enabled: _audioEnabled,
        ),
      );
    }
    _previousPhase = _trackingLost ? null : _metrics.isInhaling;
    setState(() {});
  }

  void _onValidation(ValidationStatus validation) {
    if (!mounted) return;
    setState(() {
      if (!validation.isOk) {
        _markTrackingLost(
          validation.hint.isEmpty
              ? 'Waiting for a clear breathing signal.'
              : validation.hint,
        );
      }
      _framingHint = validation.isOk || validation.hint.isEmpty
          ? null
          : validation.hint;
      _metrics = _analyzer.updateVitals(
        breathingRate: _metrics.breathingRate,
        pulseRate: _metrics.pulseRate,
        rmssd: _metrics.rmssd,
        baevskyStressIndex: _metrics.baevskyStressIndex,
        framingHint: _framingHint,
      );
    });
  }

  void _resetSessionSignalState() {
    _analyzer.reset();
    _metrics = _analyzer.currentMetrics;
    _trackingLost = false;
    _sdkStatus = ProcessingStatus.starting;
    _framingHint = null;
    _lastTraceReceivedAt = null;
    _previousPhase = null;
    _remainingSeconds = widget.config.durationSeconds;
    _startBreathingRate = null;
    _endBreathingRate = null;
    _firstRmssd = null;
    _latestRmssd = null;
    _ratioTotal = 0;
    _ratioSamples = 0;
  }

  void _markTrackingLost(String hint) {
    if (_trackingLost) return;
    _analyzer.resetBreathingSignal();
    _metrics = _analyzer.currentMetrics;
    _trackingLost = true;
    _framingHint = hint;
    _lastTraceReceivedAt = null;
    _previousPhase = null;
  }

  void _checkTraceFreshness() {
    if (!_isRunning || _trackingLost) return;
    final lastTrace = _lastTraceReceivedAt ?? _sessionStartedAt;
    if (lastTrace == null ||
        DateTime.now().difference(lastTrace) <= const Duration(seconds: 3)) {
      return;
    }
    setState(() {
      _markTrackingLost('Waiting for a breathing signal. Check your framing.');
    });
  }

  void _setSessionError(String message) {
    if (!mounted) return;
    setState(() => _sessionError = message);
  }

  void _handleSdkFailure(Object error) {
    if (!mounted) return;
    setState(() {
      _isStarting = false;
      _sdkStatus = ProcessingStatus.error;
      _sessionError = 'SmartSpectra stopped after a camera or SDK error.';
      _sdkErrorDetails = error is SmartSpectraException
          ? '${error.runtimeType}: code=${error.code.name}, '
              'retryable=${error.retryable}\n${error.message}'
          : '${error.runtimeType}: $error';
      _markTrackingLost('Waiting for the camera to recover.');
    });
  }

  String get _countdownLabel {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _finishSession() async {
    if (_isFinishing || !_isRunning) return;
    _isFinishing = true;
    _countdownTimer?.cancel();
    setState(() => _isRunning = false);
    try {
      await _spectra.stop();
    } catch (_) {
      // Saving the local summary does not depend on camera shutdown succeeding.
    }
    await _audioCues.onSessionComplete(enabled: _audioEnabled);

    final elapsedSeconds = DateTime.now()
        .difference(_sessionStartedAt ?? DateTime.now())
        .inSeconds
        .clamp(1, widget.config.durationSeconds)
        .toInt();
    final record = SessionRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      completedAt: DateTime.now(),
      durationSeconds: elapsedSeconds,
      patternName: widget.config.pattern.displayName,
      avgExhaleInhaleRatio: _ratioSamples == 0
          ? _metrics.exhaleInhaleRatio
          : _ratioTotal / _ratioSamples,
      smoothnessScore: _metrics.smoothnessScore,
      startBreathingRate: _startBreathingRate,
      endBreathingRate: _endBreathingRate,
      hrvRmssdDelta: _firstRmssd != null && _latestRmssd != null
          ? _latestRmssd! - _firstRmssd!
          : null,
    );

    try {
      await widget.storage.saveSession(record);
    } catch (error) {
      _isFinishing = false;
      _setSessionError('Could not save this session: $error');
      return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _SessionSummarySheet(record: record),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _saveAudioPreference(bool enabled) async {
    setState(() => _audioEnabled = enabled);
    await widget.storage.saveConfig(
      widget.config.copyWith(eyesClosedAudio: enabled),
    );
  }

  void _onSdkStatus(ProcessingStatus status) {
    if (!mounted) return;
    setState(() {
      _sdkStatus = status;
      if (status == ProcessingStatus.error) {
        _sessionError = 'SmartSpectra stopped after a camera or SDK error.';
        _sdkErrorDetails ??=
            'ProcessingStatus.error was received without an exception payload.';
        _markTrackingLost('Waiting for the camera to recover.');
      } else if (status == ProcessingStatus.running) {
        _sessionError = null;
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _metricsSubscription?.cancel();
    _validationSubscription?.cancel();
    _errorSubscription?.cancel();
    _statusSubscription?.cancel();
    _audioCues.dispose();
    if (_isRunning || _isStarting) unawaited(_spectra.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isReadyToStart = _apiKey.isNotEmpty && _cameraGranted && _isPrepared;
    return Scaffold(
      appBar: AppBar(title: const Text('Breathing session')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: CadenceColors.softEmerald,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.phonelink_lock_rounded,
                      size: 17,
                      color: CadenceColors.primary,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Live only · No video saved',
                      style: textTheme.labelMedium?.copyWith(
                        color: CadenceColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 300,
                child: SmartSpectraPreview(
                  onReady: _onPreviewReady,
                  placeholder: _CameraPlaceholder(
                    hint: _framingHint ?? 'Camera preview will appear here.',
                  ),
                ),
              ),
            ),
            if (_sessionError != null) ...[
              const SizedBox(height: 10),
              _SessionNotice(
                message: _sessionError!,
                isError: true,
                details: _sdkErrorDetails,
              ),
              if (_sdkStatus == ProcessingStatus.error) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _isStarting ? null : _retrySession,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(
                      _isStarting ? 'Restarting session' : 'Retry session',
                    ),
                  ),
                ),
              ],
            ] else if (_framingHint != null) ...[
              const SizedBox(height: 10),
              _SessionNotice(message: _framingHint!, isError: false),
            ] else ...[
              const SizedBox(height: 10),
              _SessionNotice(
                message: _sdkStatus == ProcessingStatus.starting
                    ? 'Starting the camera. Keep your face and upper chest in view.'
                    : _isRunning && _lastTraceReceivedAt == null
                        ? 'Waiting for a breathing trace. Keep the camera steady and avoid talking or moving.'
                        : _isRunning
                            ? 'Keep the camera steady and breathe comfortably.'
                            : 'Frames are processed on-device. The SDK contacts Presage to verify its key and load its model.',
                isError: false,
              ),
            ],
            const SizedBox(height: 18),
            Center(
              child: Text(
                _countdownLabel,
                style: textTheme.displaySmall?.copyWith(
                  color: CadenceColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: CadenceColors.softEmerald,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _trackingLost || _metrics.recentTrace.length < 2
                      ? 'Finding your rhythm'
                      : _metrics.isInhaling
                          ? 'Inhale'
                          : 'Exhale',
                  style: textTheme.labelLarge?.copyWith(
                    color: CadenceColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: BreathWaveWidget(samples: _metrics.recentTrace),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _LiveMetric(
                  label: 'Exhale:Inhale Ratio',
                  value: _metrics.exhaleInhaleRatio.toStringAsFixed(2),
                  icon: Icons.swap_vert_rounded,
                ),
                _LiveMetric(
                  label: 'Smoothness',
                  value: '${_metrics.smoothnessScore.round()}%',
                  icon: Icons.waves_rounded,
                ),
                _LiveMetric(
                  label: 'Pulse (BPM)',
                  value: _metrics.pulseRate?.round().toString() ?? '--',
                  icon: Icons.favorite_border_rounded,
                ),
                _LiveMetric(
                  label: 'HRV Calibration',
                  value: _metrics.isHrvCalibrated
                      ? 'HRV Ready'
                      : 'Calibrating (0–60s)',
                  icon: Icons.hourglass_bottom_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                value: _audioEnabled,
                onChanged: _saveAudioPreference,
                secondary: const Icon(
                  Icons.headphones_rounded,
                  color: CadenceColors.primary,
                ),
                title: const Text('Eyes-Closed Audio Cues'),
                subtitle: const Text('Short optional sound and haptic cues'),
                activeTrackColor: CadenceColors.accent,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRunning && !_isFinishing
                    ? _finishSession
                    : null,
                icon: _isFinishing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.stop_circle_outlined),
                label: Text(_isFinishing ? 'Saving Session' : 'Stop & Save'),
              ),
            ),
            if (!isReadyToStart && !_isRunning) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Back to setup'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CadenceColors.primaryText,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 40,
                color: CadenceColors.surface,
              ),
              const SizedBox(height: 10),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CadenceColors.surface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionNotice extends StatelessWidget {
  const _SessionNotice({
    required this.message,
    required this.isError,
    this.details,
  });

  final String message;
  final bool isError;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : CadenceColors.secondaryText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isError ? Icons.info_outline_rounded : Icons.lightbulb_outline_rounded,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      height: 1.4,
                    ),
              ),
              if (details != null) ...[
                const SizedBox(height: 4),
                SelectableText(
                  details!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CadenceColors.secondaryText,
                        fontFamily: 'monospace',
                        height: 1.35,
                      ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveMetric extends StatelessWidget {
  const _LiveMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 48) / 2,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: CadenceColors.primary),
              const SizedBox(height: 9),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: CadenceColors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CadenceColors.secondaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionSummarySheet extends StatelessWidget {
  const _SessionSummarySheet({required this.record});

  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Session Summary',
              style: textTheme.headlineSmall?.copyWith(
                color: CadenceColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${record.patternName} · ${record.durationSeconds} seconds',
              style: textTheme.bodyMedium?.copyWith(
                color: CadenceColors.secondaryText,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _SummaryValue(
                    label: 'Smoothness',
                    value: '${record.smoothnessScore.round()}%',
                  ),
                ),
                Expanded(
                  child: _SummaryValue(
                    label: 'Exhale:Inhale',
                    value: record.avgExhaleInhaleRatio.toStringAsFixed(2),
                  ),
                ),
              ],
            ),
            if (record.endBreathingRate != null) ...[
              const SizedBox(height: 12),
              Text(
                'Breathing rate: ${record.endBreathingRate!.toStringAsFixed(1)} per minute',
                style: textTheme.bodyMedium?.copyWith(
                  color: CadenceColors.secondaryText,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: CadenceColors.primary,
                fontWeight: FontWeight.w700,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CadenceColors.secondaryText,
              ),
        ),
      ],
    );
  }
}