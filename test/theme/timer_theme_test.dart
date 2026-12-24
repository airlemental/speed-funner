import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/screens/timer_style.dart';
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
        CheckpointTimer(title: 'Checkpoint 1', duration: Duration(seconds: 20)),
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
        Color.lerp(light.warning!.numberColor, dark.warning!.numberColor, 0.5),
      );
    });

    test('returns itself when the other theme is not a TimerTheme', () {
      expect(light.lerp(null, 0.5), same(light));
    });
  });

  group('TimerTheme.copyWith', () {
    const style = TimerStyle(numberColor: Colors.purple);
    const original = TimerTheme(
      borderColor: Colors.grey,
      normal: TimerStyle(numberColor: Colors.black),
    );

    test('replaces the fields it is given', () {
      final copy =
          original.copyWith(
                borderColor: Colors.blue,
                backgroundColor: Colors.white,
                numberColor: Colors.green,
                labelColor: Colors.amber,
                normal: style,
                caution: style,
                warning: style,
              )
              as TimerTheme;

      expect(copy.borderColor, Colors.blue);
      expect(copy.backgroundColor, Colors.white);
      expect(copy.numberColor, Colors.green);
      expect(copy.labelColor, Colors.amber);
      expect(copy.normal, same(style));
      expect(copy.caution, same(style));
      expect(copy.warning, same(style));
    });

    test('keeps the fields it is not given', () {
      final copy = original.copyWith() as TimerTheme;

      expect(copy.borderColor, Colors.grey);
      expect(copy.normal, same(original.normal));
    });
  });

  group('TimerStyle.lerp', () {
    test('returns null only when both styles are null', () {
      expect(TimerStyle.lerp(null, null, 0.5), isNull);
      expect(
        TimerStyle.lerp(
          null,
          const TimerStyle(numberColor: Color(0xFFFF0000)),
          1,
        )?.numberColor,
        const Color(0xFFFF0000),
      );
    });
  });

  for (final (from, to) in [
    (ThemeMode.dark, ThemeMode.light),
    (ThemeMode.light, ThemeMode.dark),
  ]) {
    testWidgets('timers build through the animated switch from $from to $to', (
      tester,
    ) async {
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
