import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_funner/main.dart' as app;
import 'package:speed_funner/screens/timer_orchestration.dart';

ThemeMode? _themeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

/// Runs the real `main()` and returns what it logged.
Future<List<String>> _runMain(WidgetTester tester) async {
  final logged = <String>[];
  final originalDebugPrint = debugPrint;
  debugPrint = (message, {wrapWidth}) => logged.add(message ?? '');
  try {
    app.main();
    await tester.pumpAndSettle();
  } finally {
    // Flutter fails the test if debugPrint is still replaced when the body ends.
    debugPrint = originalDebugPrint;
  }
  return logged;
}

void main() {
  group('main', () {
    testWidgets('starts in dark mode when no theme is saved', (tester) async {
      SharedPreferences.setMockInitialValues({});

      final logged = await _runMain(tester);

      expect(find.byType(TimerOrchestration), findsOneWidget);
      expect(_themeMode(tester), ThemeMode.dark);
      expect(logged.single, contains('with the dark theme'));
    });

    testWidgets('starts in the saved light theme', (tester) async {
      SharedPreferences.setMockInitialValues({'themeMode': 'light'});

      final logged = await _runMain(tester);

      expect(_themeMode(tester), ThemeMode.light);
      expect(
        logged.single,
        matches(
          RegExp(
            r'^Speed Funner started at \d\d:\d\d:\d\d with the light theme$',
          ),
        ),
      );
    });
  });

  group('MyApp', () {
    testWidgets('the theme buttons switch the theme and save it', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        const app.MyApp(initialThemeMode: ThemeMode.dark),
      );

      await tester.tap(find.byTooltip('Set Light Theme'));
      await tester.pumpAndSettle();
      expect(_themeMode(tester), ThemeMode.light);
      expect(
        (await SharedPreferences.getInstance()).getString('themeMode'),
        'light',
      );

      await tester.tap(find.byTooltip('Set Dark Theme'));
      await tester.pumpAndSettle();
      expect(_themeMode(tester), ThemeMode.dark);
      expect(
        (await SharedPreferences.getInstance()).getString('themeMode'),
        'dark',
      );
    });
  });
}
