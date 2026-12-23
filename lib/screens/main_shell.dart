import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';
import '../theme/cadence_theme.dart';
import 'configure_tab.dart';
import 'home_tab.dart';
import 'progress_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.storage});

  final LocalStorageService storage;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _refreshKey = 0;

  void _refreshAfterSession() {
    setState(() => _refreshKey++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeTab(
            key: ValueKey('home-$_refreshKey'),
            storage: widget.storage,
            onJumpToConfigure: () => setState(() => _currentIndex = 1),
          ),
          ConfigureTab(
            storage: widget.storage,
            onSessionReturned: _refreshAfterSession,
          ),
          ProgressTab(
            key: ValueKey('progress-$_refreshKey'),
            storage: widget.storage,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) =>
            setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_rounded),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: _BreatheNavigationIcon(selected: false),
            selectedIcon: _BreatheNavigationIcon(selected: true),
            label: 'Breathe',
          ),
          const NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

class _BreatheNavigationIcon extends StatelessWidget {
  const _BreatheNavigationIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 36,
      decoration: BoxDecoration(
        color: CadenceColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: CadenceColors.primary.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: const Icon(Icons.air_rounded, color: CadenceColors.surface),
    );
  }
}