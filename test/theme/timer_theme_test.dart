import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/theme/theme_manager.dart';
import 'package:speed_funner/theme/timer_theme.dart';
import 'package:speed_funner/widgets/checkpoint_timer.dart';
import 'package:speed_funner/widgets/timer_display.dart';

Widget _app(ThemeMode mode) => MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      home: const Scaffold(
        body: Column(
          children: [
            TimerDisplay(duration: Duration(seconds: 90)),
            CheckpointTimer(
                title: 'Checkpoint 1', duration: Duration(seconds: 20)),
          ],
        ),
      ),
    );

void main() {
  group('TimerTheme.lerp', () {
    final light = AppTheme.lightTheme.extension<TimerTheme>()!;
    final dark = AppTheme.darkTheme.extension<TimerTheme>()!;

    test('keeps every timer style partway through a theme change', () {
      final mid = light.lerp(dark, 0.5) as TimerTheme;

      expect(mid.normal, isNotNull);
      expect(mid.caution, isNotNull);
      expect(mid.warning, isNotNull);
      expect(
          mid.warning!.numberColor,
          Color.lerp(
              light.warning!.numberColor, dark.warning!.numberColor, 0.5));
    });

    test('returns itself when the other theme is not a TimerTheme', () {
      expect(light.lerp(null, 0.5), same(light));
    });
  });

  for (final (from, to) in [
    (ThemeMode.dark, ThemeMode.light),
    (ThemeMode.light, ThemeMode.dark),
  ]) {
    testWidgets('timers build through the animated switch from $from to $to',
        (tester) async {
      await tester.pumpWidget(_app(from));
      await tester.pumpWidget(_app(to));

      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
