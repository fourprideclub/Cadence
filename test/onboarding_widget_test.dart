import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cadence/screens/main_shell.dart';
import 'package:cadence/screens/onboarding_screen.dart';
import 'package:cadence/services/local_storage_service.dart';
import 'package:cadence/theme/cadence_theme.dart';

void main() {
  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await LocalStorageService.initialize();
  });

  Widget themedApp(Widget home) {
    return MaterialApp(theme: cadenceLightTheme(), home: home);
  }

  Future<void> openFaqPage(WidgetTester tester) async {
    await tester.pumpWidget(themedApp(OnboardingScreen(storage: storage)));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('welcome page advances to FAQ cards', (tester) async {
    await tester.pumpWidget(themedApp(OnboardingScreen(storage: storage)));

    expect(find.text('Welcome to Cadence'), findsOneWidget);
    expect(find.text('Real-time camera breath wave'), findsOneWidget);
    expect(find.text('100% on-device privacy'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Good to know'), findsOneWidget);
    expect(
      find.text('How does diaphragmatic breathing engage the diaphragm?'),
      findsOneWidget,
    );
  });

  testWidgets('FAQ category chips filter their cards', (tester) async {
    await openFaqPage(tester);
    await tester.tap(find.text('For Men'));
    await tester.pumpAndSettle();
    expect(
      find.text('How does breathing fit with core bracing and training recovery?'),
      findsOneWidget,
    );
    expect(
      find.text('How do the pelvic floor and core coordinate with breathing?'),
      findsNothing,
    );

    await tester.tap(find.text('For Women'));
    await tester.pumpAndSettle();
    expect(
      find.text('How do the pelvic floor and core coordinate with breathing?'),
      findsOneWidget,
    );
    expect(
      find.text('How does breathing fit with core bracing and training recovery?'),
      findsNothing,
    );

    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();
    expect(
      find.text('How does diaphragmatic breathing engage the diaphragm?'),
      findsOneWidget,
    );
    expect(
      find.text('How do the pelvic floor and core coordinate with breathing?'),
      findsNothing,
    );
  });

  testWidgets('main shell shows and switches among three tabs', (tester) async {
    await tester.pumpWidget(themedApp(MainShell(storage: storage)));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Breathe'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('A steadier rhythm, one breath at a time.'), findsOneWidget);

    await tester.tap(find.text('Breathe'));
    await tester.pumpAndSettle();
    expect(find.text('Session setup'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress'), findsOneWidget);
  });
}