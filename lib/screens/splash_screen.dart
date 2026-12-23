import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    unawaited(_initializeAndRoute());
  }

  Future<void> _initializeAndRoute() async {
    final stopwatch = Stopwatch()..start();
    final preferences = await SharedPreferences.getInstance();
    final storage = LocalStorageService(preferences: preferences);
    final remaining = const Duration(milliseconds: 1600) - stopwatch.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
    if (!mounted) return;

    final destination = storage.hasCompletedOnboarding()
        ? MainShell(storage: storage)
        : OnboardingScreen(storage: storage);
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BreathingMark(controller: _controller),
            const SizedBox(height: 32),
            Text(
              'Cadence',
              style: textTheme.displaySmall?.copyWith(
                color: CadenceColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Camera-Guided Breath Coach',
              style: textTheme.bodyLarge?.copyWith(
                color: CadenceColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreathingMark extends StatelessWidget {
  const _BreathingMark({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 184,
      height: 184,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              for (var index = 0; index < 3; index++)
                _ring(index),
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: CadenceColors.softEmerald,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.air_rounded,
                  size: 38,
                  color: CadenceColors.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ring(int index) {
    final progress = (controller.value + index / 3) % 1;
    final scale = 0.62 + progress * 0.38;
    return Opacity(
      opacity: 0.2 + (1 - progress) * 0.45,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 156,
          height: 156,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: index == 1 ? CadenceColors.accent : CadenceColors.primary,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}