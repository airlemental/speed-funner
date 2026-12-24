import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/theme/theme_manager.dart';
import 'package:speed_funner/theme/timer_theme.dart';
import 'package:speed_funner/widgets/checkpoint_timer.dart';

final _timerTheme = AppTheme.darkTheme.extension<TimerTheme>()!;

Future<void> _pump(WidgetTester tester, Duration duration) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: CheckpointTimer(title: 'Checkpoint 2', duration: duration),
      ),
    ),
  );
}

/// Seconds are always the last digits shown, even when minutes repeat the value.
Color? _secondsColor(WidgetTester tester, String seconds) =>
    tester.widgetList<Text>(find.text(seconds)).last.style?.color;

void main() {
  group('CheckpointTimer', () {
    testWidgets('shows its title and the time as hours, minutes, seconds', (
      tester,
    ) async {
      await _pump(tester, const Duration(hours: 1, minutes: 2, seconds: 3));

      for (final text in ['Checkpoint 2', '01', '02', '03']) {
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

    testWidgets('uses the warning style from 30 seconds down', (tester) async {
      await _pump(tester, const Duration(seconds: 30));

      expect(_secondsColor(tester, '30'), _timerTheme.warning!.numberColor);
    });

    testWidgets('shows EXPIRED in warning style at zero', (tester) async {
      await _pump(tester, Duration.zero);

      expect(find.text('EXPIRED'), findsOneWidget);
      expect(find.text('Checkpoint 2'), findsNothing);
      expect(
        tester.widget<Text>(find.text('EXPIRED')).style?.color,
        _timerTheme.warning!.labelColor,
      );
    });
  });
}
