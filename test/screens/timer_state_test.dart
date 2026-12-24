import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/screens/timer_state.dart';

void main() {
  group('TimerState', () {
    test('defaults to a stopped five-minute count-up timer', () {
      const state = TimerState();

      expect(state.timerMode, TimerMode.countUp);
      expect(state.mainDuration, Duration.zero);
      expect(state.countdownStartTime, const Duration(minutes: 5));
      expect(state.checkpointCount, 1);
      expect(state.isRunning, isFalse);
      expect(state.initialCheckpointDurations, isEmpty);
    });

    test('copyWith with no arguments returns an equal state', () {
      const state = TimerState(timerMode: TimerMode.countDown);

      expect(state.copyWith(), state);
    });

    test('copyWith replaces only the fields it is given', () {
      const state = TimerState();
      final changed = state.copyWith(
        timerMode: TimerMode.countDownEvenCheckpoints,
        mainDuration: const Duration(seconds: 42),
        countdownStartTime: const Duration(minutes: 2),
        checkpointCount: 3,
        isRunning: true,
        initialCheckpointDurations: const [Duration(seconds: 40)],
      );

      expect(changed.timerMode, TimerMode.countDownEvenCheckpoints);
      expect(changed.mainDuration, const Duration(seconds: 42));
      expect(changed.countdownStartTime, const Duration(minutes: 2));
      expect(changed.checkpointCount, 3);
      expect(changed.isRunning, isTrue);
      expect(changed.initialCheckpointDurations, const [Duration(seconds: 40)]);
      expect(state.copyWith(isRunning: true).timerMode, state.timerMode);
    });

    test('states with the same values are equal and share a hash code', () {
      final a = const TimerState().copyWith(
        initialCheckpointDurations: [const Duration(seconds: 5)],
      );
      final b = const TimerState().copyWith(
        initialCheckpointDurations: [const Duration(seconds: 5)],
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('states differing in any field are not equal', () {
      const base = TimerState();

      expect(base.copyWith(timerMode: TimerMode.countDown), isNot(base));
      expect(
        base.copyWith(mainDuration: const Duration(seconds: 1)),
        isNot(base),
      );
      expect(
        base.copyWith(countdownStartTime: const Duration(minutes: 1)),
        isNot(base),
      );
      expect(base.copyWith(checkpointCount: 2), isNot(base));
      expect(base.copyWith(isRunning: true), isNot(base));
      expect(
        base.copyWith(initialCheckpointDurations: [const Duration(seconds: 1)]),
        isNot(base),
      );
    });
  });
}
