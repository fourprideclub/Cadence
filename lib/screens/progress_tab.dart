import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/session_record.dart';
import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key, required this.storage});

  final LocalStorageService storage;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sessions = widget.storage.loadSessions();
    final averageRatio = sessions.isEmpty
        ? 0.0
        : sessions.fold<double>(
              0,
              (sum, session) => sum + session.avgExhaleInhaleRatio,
            ) /
            sessions.length;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          Text(
            'Your progress',
            style: textTheme.headlineMedium?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A private snapshot of your practice.',
            style: textTheme.bodyLarge?.copyWith(
              color: CadenceColors.secondaryText,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ProgressMetric(
                label: 'Best Streak',
                value: '${widget.storage.getBestStreak()} days',
                icon: Icons.local_fire_department_rounded,
              ),
              _ProgressMetric(
                label: 'Total Sessions',
                value: '${sessions.length}',
                icon: Icons.event_available_rounded,
              ),
              _ProgressMetric(
                label: 'Avg. Exhale/Inhale Ratio',
                value: averageRatio.toStringAsFixed(2),
                icon: Icons.swap_vert_rounded,
              ),
              _ProgressMetric(
                label: 'Avg. Smoothness',
                value: '${widget.storage.getAverageSmoothness().round()}%',
                icon: Icons.waves_rounded,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Weekly Smoothness',
            style: textTheme.titleLarge?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              child: Column(
                children: [
                  SizedBox(
                    height: 178,
                    child: CustomPaint(
                      size: const Size(double.infinity, 178),
                      painter: _WeeklySmoothnessPainter(sessions: sessions),
                    ),
                  ),
                  if (sessions.isEmpty)
                    Text(
                      'Completed sessions will appear here.',
                      style: textTheme.bodySmall?.copyWith(
                        color: CadenceColors.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Sessions',
            style: textTheme.titleLarge?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (sessions.isEmpty)
            Text(
              'No sessions yet. Your summaries stay on this device.',
              style: textTheme.bodyMedium?.copyWith(
                color: CadenceColors.secondaryText,
              ),
            )
          else
            for (final session in sessions.take(10))
              _SessionRecordCard(session: session),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.phonelink_lock_rounded,
                        color: CadenceColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Privacy & Local Data',
                        style: textTheme.titleMedium?.copyWith(
                          color: CadenceColors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Session summaries are stored on this phone. You can remove them at any time.',
                    style: textTheme.bodySmall?.copyWith(
                      color: CadenceColors.secondaryText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _confirmDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete All Local Data'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                        side: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .error
                              .withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() {});
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('Delete all local data?'),
        content: const Text(
          'This removes saved session summaries and your session preferences from this phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.storage.deleteAllData();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local session data deleted.')),
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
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
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: CadenceColors.primary),
              const SizedBox(height: 16),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: CadenceColors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

class _SessionRecordCard extends StatelessWidget {
  const _SessionRecordCard({required this.session});

  final SessionRecord session;

  @override
  Widget build(BuildContext context) {
    final localDate = session.completedAt.toLocal();
    final date = '${_monthNames[localDate.month - 1]} ${localDate.day}, ${localDate.year}';
    final duration = session.durationSeconds % 60 == 0
        ? '${session.durationSeconds ~/ 60} min'
        : '${session.durationSeconds} sec';
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    date,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                if (session.hrvRmssdDelta != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: CadenceColors.softEmerald,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '60s HRV',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: CadenceColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$duration · ${session.patternName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CadenceColors.secondaryText,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _RecordValue(
                  label: 'Smoothness',
                  value: '${session.smoothnessScore.round()}%',
                ),
                _RecordValue(
                  label: 'Exhale:Inhale',
                  value: session.avgExhaleInhaleRatio.toStringAsFixed(2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordValue extends StatelessWidget {
  const _RecordValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: CadenceColors.secondaryText,
            ),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class _WeeklySmoothnessPainter extends CustomPainter {
  const _WeeklySmoothnessPainter({required this.sessions});

  final List<SessionRecord> sessions;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const horizontalPadding = 12.0;
    const topPadding = 12.0;
    const bottomPadding = 28.0;
    final chartWidth = size.width - horizontalPadding * 2;
    final chartHeight = size.height - topPadding - bottomPadding;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final slotWidth = chartWidth / 7;
    final barWidth = math.min(28.0, slotWidth * 0.52);
    final values = <double>[];

    for (var index = 0; index < 7; index++) {
      final date = todayDate.subtract(Duration(days: 6 - index));
      final daySessions = sessions.where((session) {
        final local = session.completedAt.toLocal();
        return local.year == date.year &&
            local.month == date.month &&
            local.day == date.day;
      });
      if (daySessions.isEmpty) {
        values.add(0);
      } else {
        values.add(
          daySessions.fold<double>(
                0,
                (sum, session) => sum + session.smoothnessScore,
              ) /
              daySessions.length,
        );
      }
    }

    final baselineY = topPadding + chartHeight;
    canvas.drawLine(
      Offset(horizontalPadding, baselineY),
      Offset(size.width - horizontalPadding, baselineY),
      Paint()
        ..color = CadenceColors.border
        ..strokeWidth = 1,
    );
    final weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    for (var index = 0; index < 7; index++) {
      final centerX = horizontalPadding + slotWidth * (index + 0.5);
      final barHeight = values[index] <= 0
          ? 0.0
          : chartHeight * values[index].clamp(0, 100) / 100;
      if (barHeight > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              centerX - barWidth / 2,
              baselineY - barHeight,
              barWidth,
              barHeight,
            ),
            const Radius.circular(8),
          ),
          Paint()..color = CadenceColors.primary,
        );
      }
      final label = TextPainter(
        text: TextSpan(
          text: weekdayLabels[(todayDate.subtract(Duration(days: 6 - index)).weekday - 1) % 7],
          style: const TextStyle(
            color: CadenceColors.secondaryText,
            fontSize: 11,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(centerX - label.width / 2, baselineY + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklySmoothnessPainter oldDelegate) =>
      !identical(oldDelegate.sessions, sessions);
}