import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/onboarding_content.dart';
import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';
import 'main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.storage});

  final LocalStorageService storage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<String> _categories = [
    'All',
    'General',
    'For Men',
    'For Women',
  ];

  final PageController _pageController = PageController();
  int _pageIndex = 0;
  String _activeCategory = 'All';
  bool _isFinishing = false;

  List<FaqCardItem> get _filteredFaqs => _activeCategory == 'All'
      ? onboardingFaqs
      : onboardingFaqs
          .where((faq) => faq.category == _activeCategory)
          .toList();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goForward() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _finish({required bool requestCamera}) async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);
    if (requestCamera) {
      try {
        await Permission.camera.request();
      } catch (_) {
        // Camera access is optional; the app remains available without it.
      }
    }
    await widget.storage.setOnboardingCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            MainShell(storage: widget.storage),
        transitionDuration: const Duration(milliseconds: 420),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                children: [
                  _welcomePage(textTheme),
                  _faqPage(textTheme),
                  _privacyPage(textTheme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _pageIndex == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _pageIndex == index
                              ? CadenceColors.primary
                              : CadenceColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isFinishing
                          ? null
                          : _pageIndex < 2
                              ? _goForward
                              : () => _finish(requestCamera: true),
                      icon: Icon(
                        _pageIndex < 2
                            ? Icons.arrow_forward_rounded
                            : Icons.camera_alt_rounded,
                      ),
                      label: Text(
                        _pageIndex < 2
                            ? 'Continue'
                            : 'Allow Camera & Get Started',
                      ),
                    ),
                  ),
                  if (_pageIndex == 2) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _isFinishing
                          ? null
                          : () => _finish(requestCamera: false),
                      child: const Text('Skip for now & explore'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcomePage(TextTheme textTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: CadenceColors.softEmerald,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.air_rounded,
                color: CadenceColors.primary,
                size: 54,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Welcome to Cadence',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: CadenceColors.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Build awareness of your breathing rhythm.\n'
            'Follow a live camera-guided breath wave.\n'
            'Move at a pace that feels comfortable.',
            style: textTheme.bodyLarge?.copyWith(
              color: CadenceColors.secondaryText,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 26),
          _WelcomeHighlight(
            icon: Icons.graphic_eq_rounded,
            title: 'Real-time camera breath wave',
            subtitle: 'A visual rhythm while a session is active',
          ),
          _WelcomeHighlight(
            icon: Icons.headphones_rounded,
            title: 'Eyes-closed audio cues',
            subtitle: 'Optional guidance for a quieter session',
          ),
          _WelcomeHighlight(
            icon: Icons.phonelink_lock_rounded,
            title: '100% on-device privacy',
            subtitle: 'Camera frames are not saved',
          ),
        ],
      ),
    );
  }

  Widget _faqPage(TextTheme textTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good to know',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: CadenceColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Short notes on breathing, posture and everyday practice.',
            style: textTheme.bodyMedium?.copyWith(
              color: CadenceColors.secondaryText,
            ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final selected = _activeCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _activeCategory = category),
                    selectedColor: CadenceColors.softEmerald,
                    side: BorderSide(
                      color: selected
                          ? CadenceColors.accent
                          : CadenceColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: selected
                          ? CadenceColors.primary
                          : CadenceColors.secondaryText,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          for (final faq in _filteredFaqs) _FaqCard(item: faq),
        ],
      ),
    );
  }

  Widget _privacyPage(TextTheme textTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: CadenceColors.softEmerald,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: CadenceColors.primary,
              size: 36,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Camera access, on your terms',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: CadenceColors.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Choose whether to use the camera. You can explore without granting access.',
            style: textTheme.bodyLarge?.copyWith(
              color: CadenceColors.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          const _PrivacyItem(
            text:
                'Live camera frames are processed only during an active session and are never saved.',
          ),
          const _PrivacyItem(
            text: 'SDK telemetry is disabled by default.',
          ),
          const _PrivacyItem(
            text:
                'Optional session summaries stay on your phone, with one-tap delete anytime.',
          ),
          const _PrivacyItem(
            text:
                'Cadence is not a medical tool; it is designed for everyday wellbeing and breath training only.',
          ),
        ],
      ),
    );
  }
}

class _WelcomeHighlight extends StatelessWidget {
  const _WelcomeHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: CadenceColors.primary, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: CadenceColors.primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CadenceColors.secondaryText,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.item});

  final FaqCardItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: CadenceColors.softEmerald,
            child: Icon(item.icon, color: CadenceColors.primary, size: 21),
          ),
          title: Text(
            item.question,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: CadenceColors.primaryText,
                  fontWeight: FontWeight.w600,
                ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                item.answer,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CadenceColors.secondaryText,
                      height: 1.5,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: CadenceColors.softEmerald,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CadenceColors.primaryText,
                      ),
                  children: [
                    const TextSpan(
                      text: 'Key Takeaway  ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: item.takeaway),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyItem extends StatelessWidget {
  const _PrivacyItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: CadenceColors.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CadenceColors.primaryText,
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}