import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cadence/screens/configure_tab.dart';
import 'package:cadence/screens/home_tab.dart';
import 'package:cadence/screens/progress_tab.dart';
import 'package:cadence/services/local_storage_service.dart';
import 'package:cadence/theme/cadence_theme.dart';

void main() {
  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await LocalStorageService.initialize();
  });

  Widget app(Widget child) => MaterialApp(
        theme: cadenceLightTheme(),
        home: Scaffold(body: child),
      );

  testWidgets('Home shows local stats, facts and video guides', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      app(HomeTab(storage: storage, onJumpToConfigure: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Total Sessions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Did You Know?'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('home-scroll')),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('The diaphragm is always at work'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('home-scroll')),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Did You Know?'), findsOneWidget);
    expect(find.text('The diaphragm is always at work'), findsOneWidget);

    final homeScrollable = find.descendant(
      of: find.byKey(const ValueKey('home-scroll')),
      matching: find.byType(Scrollable),
    ).first;

    await tester.scrollUntilVisible(
      find.text('Watch & Learn'),
      200,
      scrollable: homeScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Watch & Learn'), findsOneWidget);

    for (final title in const [
      'Diaphragmatic Breathing Basics',
      'Practice a Comfortable Belly Breath',
      'Breathing Posture and Rib Movement',
      'Easy Paced Breathing Practice',
    ]) {
      await tester.scrollUntilVisible(
        find.text(title),
        200,
        scrollable: homeScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('Configure tab exposes choices and saves audio setting',
      (tester) async {
    await tester.pumpWidget(app(ConfigureTab(storage: storage)));

    expect(find.text('90s'), findsOneWidget);
    expect(find.text('2 min'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('4-6 Downshift'), findsOneWidget);
    expect(find.text('5-5 Coherent'), findsOneWidget);
    expect(find.text('Box 4-4-4-4'), findsOneWidget);
    expect(find.text('Adaptive'), findsOneWidget);

    await tester.ensureVisible(find.text('5 min'));
    await tester.tap(find.text('5 min'));
    await tester.pumpAndSettle();
    expect(storage.loadConfig().durationSeconds, 300);

    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(storage.loadConfig().eyesClosedAudio, isTrue);
  });

  testWidgets('Progress confirms before deleting local data', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(app(ProgressTab(storage: storage)));

    final progressScrollable = find.byType(Scrollable).first;
    final deleteButton = find.text('Delete All Local Data');

    await tester.scrollUntilVisible(
      deleteButton,
      300,
      scrollable: progressScrollable,
    );
    await tester.pumpAndSettle();

    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Delete all local data?'), findsOneWidget);
    expect(
      find.text(
        'This removes saved session summaries and your session preferences from this phone.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Local session data deleted.'), findsOneWidget);
    expect(storage.getTotalSessions(), 0);
  });
}