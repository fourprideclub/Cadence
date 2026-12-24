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
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      app(HomeTab(storage: storage, onJumpToConfigure: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Total Sessions'), findsOneWidget);
    expect(find.text('Did You Know?'), findsOneWidget);
    expect(find.text('The diaphragm is always at work'), findsOneWidget);
    expect(find.text('Watch & Learn'), findsOneWidget);
    expect(find.text('Diaphragmatic Breathing Basics'), findsOneWidget);
    expect(find.text('Practice a Comfortable Belly Breath'), findsOneWidget);
    expect(find.text('Breathing Posture and Rib Movement'), findsOneWidget);
    expect(find.text('Easy Paced Breathing Practice'), findsOneWidget);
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
    expect(find.byTooltip('Watch 4-6 Downshift guide on YouTube'), findsOneWidget);
    expect(find.byTooltip('Watch 5-5 Coherent guide on YouTube'), findsOneWidget);
    expect(find.byTooltip('Watch Box 4-4-4-4 guide on YouTube'), findsOneWidget);
    expect(find.byTooltip('Watch Adaptive guide on YouTube'), findsOneWidget);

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