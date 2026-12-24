import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/screens/timer_cubit.dart';
import 'package:speed_funner/screens/timer_orchestration.dart';
import 'package:speed_funner/screens/timer_state.dart';
import 'package:speed_funner/theme/theme_manager.dart';
import 'package:speed_funner/widgets/checkpoint_confirmation_dialog.dart';
import 'package:speed_funner/widgets/checkpoint_timer.dart';
import 'package:speed_funner/widgets/timer_display.dart';

/// Pumps the timer screen and returns its cubit.
Future<TimerCubit> _pumpScreen(
  WidgetTester tester, {
  void Function(ThemeMode)? onThemeModeChanged,
}) async {
  late TimerCubit cubit;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: BlocProvider(
        create: (_) => cubit = TimerCubit(),
        child: TimerOrchestration(
          onThemeModeChanged: onThemeModeChanged ?? (_) {},
        ),
      ),
    ),
  );
  return cubit;
}

Future<void> _chooseMode(WidgetTester tester, String label) async {
  await tester.tap(find.byType(DropdownButtonFormField<TimerMode>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Picks [count] in the checkpoint picker and confirms it.
Future<void> _setCheckpoints(WidgetTester tester, int count) async {
  await tester.tap(find.text('Checkpoints'));
  await tester.pumpAndSettle();
  // Each picker row is 32 pixels tall.
  await tester.drag(
    find.byType(CupertinoPicker),
    Offset(0, -32.0 * (count - 1)),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Set Checkpoints'));
  await tester.pumpAndSettle();
}

Duration _checkpointDuration(WidgetTester tester, String title) => tester
    .widget<CheckpointTimer>(
      find.byWidgetPredicate((w) => w is CheckpointTimer && w.title == title),
    )
    .duration;

Duration _mainDuration(WidgetTester tester) =>
    tester.widget<TimerDisplay>(find.byType(TimerDisplay)).duration;

void main() {
  group('TimerOrchestration', () {
    testWidgets('starts as a stopped count-up timer with no extra controls', (
      tester,
    ) async {
      await _pumpScreen(tester);

      expect(find.text('Speed Run Timer'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(_mainDuration(tester), Duration.zero);
      expect(find.text('Finish Line'), findsNothing);
      expect(find.textContaining('Set Countdown'), findsNothing);
      expect(find.byType(CheckpointTimer), findsNothing);
    });

    testWidgets('the theme buttons report light and dark', (tester) async {
      final modes = <ThemeMode>[];
      await _pumpScreen(tester, onThemeModeChanged: modes.add);

      await tester.tap(find.byTooltip('Set Light Theme'));
      await tester.tap(find.byTooltip('Set Dark Theme'));

      expect(modes, [ThemeMode.light, ThemeMode.dark]);
    });

    testWidgets('Start, Stop and Reset drive the timer', (tester) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Stop'), findsOneWidget);
      expect(_mainDuration(tester), const Duration(seconds: 3));

      await tester.tap(find.text('Stop'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Start'), findsOneWidget);
      expect(_mainDuration(tester), const Duration(seconds: 3));

      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(_mainDuration(tester), Duration.zero);
    });

    testWidgets('count down shows the finish line and a countdown button', (
      tester,
    ) async {
      await _pumpScreen(tester);

      await _chooseMode(tester, 'Count down from set time');

      expect(find.text('Finish Line'), findsOneWidget);
      expect(find.text('Set Countdown: 00:05:00'), findsOneWidget);
      expect(find.text('Checkpoints'), findsNothing);
      expect(_mainDuration(tester), const Duration(minutes: 5));
    });

    testWidgets('the countdown picker keeps the time on Set Timer and Close', (
      tester,
    ) async {
      final cubit = await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down from set time');

      await tester.tap(find.text('Set Countdown: 00:05:00'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoTimerPicker), findsOneWidget);
      await tester.tap(find.text('Set Timer'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoTimerPicker), findsNothing);
      expect(cubit.state.countdownStartTime, const Duration(minutes: 5));

      await tester.tap(find.text('Set Countdown: 00:05:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoTimerPicker), findsNothing);
    });

    testWidgets('the countdown picker sets a new time', (tester) async {
      final cubit = await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down from set time');

      await tester.tap(find.text('Set Countdown: 00:05:00'));
      await tester.pumpAndSettle();
      // Scroll the minutes wheel, which shows "5 min" at first.
      await tester.drag(find.text('5'), const Offset(0, -64));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set Timer'));
      await tester.pumpAndSettle();

      expect(cubit.state.countdownStartTime, isNot(const Duration(minutes: 5)));
      expect(_mainDuration(tester), cubit.state.countdownStartTime);
    });

    for (final mode in [
      'Count down through Even Checkpoints',
      'Count down through Ragged Checkpoints',
    ]) {
      testWidgets('"$mode" shows the countdown and checkpoint buttons', (
        tester,
      ) async {
        await _pumpScreen(tester);

        await _chooseMode(tester, mode);

        expect(find.text('Final Checkpoint - Finish Line'), findsOneWidget);
        expect(find.text('Set Countdown'), findsOneWidget);
        expect(find.text('00:05:00'), findsOneWidget);
        expect(find.text('Checkpoints'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
      });
    }

    testWidgets('the two-line countdown button opens the countdown picker', (
      tester,
    ) async {
      await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');

      await tester.tap(find.text('Set Countdown'));
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoTimerPicker), findsOneWidget);
    });

    testWidgets('creating checkpoints lists them, last checkpoint on top', (
      tester,
    ) async {
      await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');

      await _setCheckpoints(tester, 4);
      expect(find.text('Checkpoints: 4'), findsOneWidget);
      await tester.tap(find.text('Create Now?'));
      await tester.pumpAndSettle();

      expect(find.byType(CheckpointTimer), findsNWidgets(3));
      expect(
        _checkpointDuration(tester, 'Checkpoint 1'),
        const Duration(seconds: 75),
      );
      expect(
        _checkpointDuration(tester, 'Checkpoint 3'),
        const Duration(seconds: 225),
      );
      expect(
        tester.getTopLeft(find.text('Checkpoint 3')).dy,
        lessThan(tester.getTopLeft(find.text('Checkpoint 1')).dy),
      );
    });

    testWidgets('checkpoints count down with the main timer and stop at zero', (
      tester,
    ) async {
      await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');
      await _setCheckpoints(tester, 4);
      await tester.tap(find.text('Create Now?'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(seconds: 5));
      expect(
        _checkpointDuration(tester, 'Checkpoint 1'),
        const Duration(seconds: 70),
      );

      await tester.pump(const Duration(seconds: 75));
      expect(_checkpointDuration(tester, 'Checkpoint 1'), Duration.zero);
      expect(find.text('EXPIRED'), findsOneWidget);

      await tester.tap(find.text('Stop'));
      await tester.pump();
    });

    testWidgets('Cancel? in the confirmation creates no checkpoints', (
      tester,
    ) async {
      await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');

      await _setCheckpoints(tester, 3);
      await tester.tap(find.text('Cancel?'));
      await tester.pumpAndSettle();

      expect(find.byType(CheckpointTimer), findsNothing);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('one checkpoint gets the nothing-to-create message', (
      tester,
    ) async {
      await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');

      await _setCheckpoints(tester, 1);

      expect(find.text('No Checkpoints to Create'), findsOneWidget);
    });

    testWidgets('Close in the checkpoint picker keeps the count', (
      tester,
    ) async {
      final cubit = await _pumpScreen(tester);
      await _chooseMode(tester, 'Count down through Even Checkpoints');

      await tester.tap(find.text('Checkpoints'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CupertinoPicker), const Offset(0, -64));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(cubit.state.checkpointCount, 1);
      expect(find.byType(CheckpointConfirmationDialog), findsNothing);
    });
  });
}
