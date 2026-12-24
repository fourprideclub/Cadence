import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/onboarding_content.dart';
import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.storage,
    required this.onJumpToConfigure,
  });

  final LocalStorageService storage;
  final VoidCallback onJumpToConfigure;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _factIndex = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fact = breathFacts[_factIndex % breathFacts.length];
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        key: const ValueKey('home-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text(
            'A steadier rhythm, one breath at a time.',
            style: textTheme.headlineMedium?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Small ideas for everyday breathing practice.',
            style: textTheme.bodyLarge?.copyWith(
              color: CadenceColors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your snapshot',
            style: textTheme.titleLarge?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              _HomeStat(
                label: 'Current Streak',
                value: '${widget.storage.getCurrentStreak()} days',
                icon: Icons.local_fire_department_rounded,
              ),
              _HomeStat(
                label: 'Total Sessions',
                value: '${widget.storage.getTotalSessions()}',
                icon: Icons.event_available_rounded,
              ),
              _HomeStat(
                label: 'Total Minutes',
                value: '${widget.storage.getTotalMinutes()}',
                icon: Icons.timer_outlined,
              ),
              _HomeStat(
                label: 'Avg. Smoothness (%)',
                value: widget.storage.getAverageSmoothness().round().toString(),
                icon: Icons.waves_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _QuickStartBanner(onTap: widget.onJumpToConfigure),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Did You Know?',
                  style: textTheme.titleLarge?.copyWith(
                    color: CadenceColors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Show another breath fact',
                onPressed: () => setState(
                  () => _factIndex = (_factIndex + 1) % breathFacts.length,
                ),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _BreathFactCard(fact: fact),
          const SizedBox(height: 20),
          Text(
            'Watch & Learn',
            style: textTheme.titleLarge?.copyWith(
              color: CadenceColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final video in curatedVideos)
            _VideoCard(video: video, onTap: () => _openVideo(context, video)),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _factIndex = (_factIndex + 1) % breathFacts.length);
  }

  Future<void> _openVideo(BuildContext context, CuratedVideo video) async {
    final uri = Uri.tryParse(video.youtubeUrl);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showLaunchError(context);
    } catch (_) {
      if (context.mounted) _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open YouTube right now.')),
    );
  }
}

class _HomeStat extends StatelessWidget {
  const _HomeStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 20, color: CadenceColors.primary),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
          ],
        ),
      ),
    );
  }
}

class _QuickStartBanner extends StatelessWidget {
  const _QuickStartBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CadenceColors.softEmerald,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CadenceColors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.air_rounded, color: CadenceColors.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready for a short reset?',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: CadenceColors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Set up your next breathing session.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CadenceColors.secondaryText,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Open session setup',
            onPressed: onTap,
            icon: const Icon(Icons.arrow_forward_rounded),
            color: CadenceColors.primary,
          ),
        ],
      ),
    );
  }
}

class _BreathFactCard extends StatelessWidget {
  const _BreathFactCard({required this.fact});

  final BreathFact fact;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fact.tag,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CadenceColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 7),
            Text(
              fact.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: CadenceColors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              fact.body,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CadenceColors.secondaryText,
                    height: 1.45,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onTap});

  final CuratedVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: CadenceColors.softEmerald,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: CadenceColors.primary,
          ),
        ),
        title: Text(video.title),
        subtitle: Text(
          '${video.channel} · ${video.duration}\n${video.thumbnailNote}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.open_in_new_rounded, size: 19),
      ),
    );
  }
}