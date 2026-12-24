import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/theme/theme_manager.dart';
import 'package:speed_funner/theme/timer_theme.dart';
import 'package:speed_funner/widgets/timer_display.dart';

final _timerTheme = AppTheme.darkTheme.extension<TimerTheme>()!;

Future<void> _pump(WidgetTester tester, Duration duration, {String? label}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: TimerDisplay(duration: duration, overrideLabel: label),
      ),
    ),
  );
}

/// Seconds are always the last digits shown, even when minutes repeat the value.
Color? _secondsColor(WidgetTester tester, String seconds) =>
    tester.widgetList<Text>(find.text(seconds)).last.style?.color;

void main() {
  group('TimerDisplay.formatDuration', () {
    test('pads every part to two digits', () {
      expect(TimerDisplay.formatDuration(Duration.zero), '00:00:00');
      expect(
        TimerDisplay.formatDuration(
          const Duration(hours: 1, minutes: 1, seconds: 1),
        ),
        '01:01:01',
      );
    });

    test('lets hours go past 24', () {
      expect(
        TimerDisplay.formatDuration(const Duration(hours: 25)),
        '25:00:00',
      );
    });
  });

  group('TimerDisplay', () {
    testWidgets('shows hours, minutes and seconds with their labels', (
      tester,
    ) async {
      await _pump(tester, const Duration(hours: 2, minutes: 34, seconds: 56));

      for (final text in ['Hours', 'Minutes', 'Seconds', '02', '34', '56']) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('uses the normal style above 60 seconds', (tester) async {
      await _pump(tester, const Duration(seconds: 61));

      expect(_secondsColor(tester, '01'), _timerTheme.normal!.numberColor);
    });

    testWidgets('uses the caution style from 60 down to 31 seconds', (
      tester,
    ) async {
      await _pump(tester, const Duration(seconds: 60));
      expect(_secondsColor(tester, '00'), _timerTheme.caution!.numberColor);

      await _pump(tester, const Duration(seconds: 31));
      expect(_secondsColor(tester, '31'), _timerTheme.caution!.numberColor);
    });

    testWidgets('uses the warning style from 30 seconds down to zero', (
      tester,
    ) async {
      await _pump(tester, const Duration(seconds: 30));
      expect(_secondsColor(tester, '30'), _timerTheme.warning!.numberColor);

      await _pump(tester, const Duration(seconds: 1));
      expect(_secondsColor(tester, '01'), _timerTheme.warning!.numberColor);
    });

    testWidgets('shows no label unless one is given', (tester) async {
      await _pump(tester, const Duration(minutes: 5));
      expect(find.text('EXPIRED'), findsNothing);

      await _pump(tester, const Duration(minutes: 5), label: 'Finish Line');
      expect(find.text('Finish Line'), findsOneWidget);
    });

    testWidgets('replaces the label with EXPIRED at zero', (tester) async {
      await _pump(tester, Duration.zero, label: 'Finish Line');

      expect(find.text('EXPIRED'), findsOneWidget);
      expect(find.text('Finish Line'), findsNothing);
    });
  });
}
