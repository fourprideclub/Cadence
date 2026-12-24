import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/session_config.dart';
import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';
import 'session_screen.dart';

class ConfigureTab extends StatefulWidget {
  const ConfigureTab({
    super.key,
    required this.storage,
    this.onSessionReturned,
  });

  final LocalStorageService storage;
  final VoidCallback? onSessionReturned;

  @override
  State<ConfigureTab> createState() => _ConfigureTabState();
}

class _ConfigureTabState extends State<ConfigureTab> {
  late SessionConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.storage.loadConfig();
  }

  void _updateConfig(SessionConfig config) {
    setState(() => _config = config);
    unawaited(widget.storage.saveConfig(config));
  }

  Future<void> _startSession() async {
    await widget.storage.saveConfig(_config);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => SessionScreen(
          storage: widget.storage,
          config: _config,
        ),
      ),
    );
    if (!mounted) return;
    widget.onSessionReturned?.call();
    setState(() => _config = widget.storage.loadConfig());
  }

  Future<void> _openPatternGuide(BreathPattern pattern) async {
    final query = switch (pattern) {
      BreathPattern.downshift46 =>
        'beginner diaphragmatic breathing 4 second inhale 6 second exhale',
      BreathPattern.coherent55 =>
        'beginner diaphragmatic breathing 5 5 coherent breathing',
      BreathPattern.box4444 =>
        'beginner diaphragmatic box breathing 4 4 4 4',
      BreathPattern.adaptive =>
        'beginner adaptive diaphragmatic breathing technique',
    };
    final uri = Uri.https(
      'www.youtube.com',
      '/results',
      {'search_query': query},
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) _showGuideLaunchError();
    } catch (_) {
      if (mounted) _showGuideLaunchError();
    }
  }

  void _showGuideLaunchError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open YouTube right now.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          Text(
            'Session setup',
            style: textTheme.headlineMedium?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your current starting point',
            style: textTheme.bodyLarge?.copyWith(
              color: CadenceColors.secondaryText,
            ),
          ),
          const SizedBox(height: 22),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duration',
                    style: textTheme.titleMedium?.copyWith(
                      color: CadenceColors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '90 seconds is recommended for the 60-second HRV calibration window.',
                    style: textTheme.bodySmall?.copyWith(
                      color: CadenceColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      _durationChip(90, '90s'),
                      _durationChip(120, '2 min'),
                      _durationChip(300, '5 min'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pacing pattern',
            style: textTheme.titleLarge?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final pattern in BreathPattern.values)
            _PatternCard(
              pattern: pattern,
              selected: _config.pattern == pattern,
              onTap: () => _updateConfig(_config.copyWith(pattern: pattern)),
              onWatchGuide: () => _openPatternGuide(pattern),
            ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              value: _config.eyesClosedAudio,
              onChanged: (value) => _updateConfig(
                _config.copyWith(eyesClosedAudio: value),
              ),
              secondary: const Icon(
                Icons.headphones_rounded,
                color: CadenceColors.primary,
              ),
              title: const Text('Eyes-Closed Audio Cues'),
              subtitle: const Text(
                'Optional sound and haptic cues announce breathing phases.',
              ),
              activeTrackColor: CadenceColors.accent,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startSession,
              icon: const Icon(Icons.air_rounded),
              label: const Text('Start Session'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _durationChip(int seconds, String label) {
    final selected = _config.durationSeconds == seconds;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: CadenceColors.softEmerald,
      side: BorderSide(
        color: selected ? CadenceColors.accent : CadenceColors.border,
      ),
      onSelected: (_) =>
          _updateConfig(_config.copyWith(durationSeconds: seconds)),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({
    required this.pattern,
    required this.selected,
    required this.onTap,
    required this.onWatchGuide,
  });

  final BreathPattern pattern;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onWatchGuide;

  String get _title => switch (pattern) {
        BreathPattern.downshift46 => '4-6 Downshift',
        BreathPattern.coherent55 => '5-5 Coherent',
        BreathPattern.box4444 => 'Box 4-4-4-4',
        BreathPattern.adaptive => 'Adaptive',
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: CadenceColors.softEmerald,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  pattern == BreathPattern.box4444
                      ? Icons.crop_square_rounded
                      : Icons.air_rounded,
                  color: CadenceColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: CadenceColors.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      pattern.shortDescription,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CadenceColors.secondaryText,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Watch $_title guide on YouTube',
                onPressed: onWatchGuide,
                icon: const Icon(Icons.play_circle_outline_rounded),
                color: CadenceColors.primary,
                visualDensity: VisualDensity.compact,
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? CadenceColors.primary
                    : CadenceColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}