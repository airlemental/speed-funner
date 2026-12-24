import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/screens/timer_cubit.dart';
import 'package:speed_funner/screens/timer_state.dart';

/// Runs [body] with a fresh cubit under fake time, then closes the cubit.
void _withCubit(void Function(TimerCubit cubit, FakeAsync async) body) {
  fakeAsync((async) {
    final cubit = TimerCubit();
    body(cubit, async);
    cubit.close();
    async.flushMicrotasks();
  });
}

void main() {
  group('TimerCubit', () {
    test('starts with the default state', () {
      _withCubit((cubit, _) => expect(cubit.state, const TimerState()));
    });

    group('count up', () {
      test('adds one second per tick while running', () {
        _withCubit((cubit, async) {
          cubit.startTimer();
          expect(cubit.state.isRunning, isTrue);

          async.elapse(const Duration(seconds: 3));
          expect(cubit.state.mainDuration, const Duration(seconds: 3));
        });
      });

      test('starting again while running does not add a second timer', () {
        _withCubit((cubit, async) {
          cubit.startTimer();
          cubit.startTimer();

          async.elapse(const Duration(seconds: 2));
          expect(cubit.state.mainDuration, const Duration(seconds: 2));
        });
      });

      test('stop freezes the time', () {
        _withCubit((cubit, async) {
          cubit.startTimer();
          async.elapse(const Duration(seconds: 2));
          cubit.stopTimer();
          async.elapse(const Duration(seconds: 5));

          expect(cubit.state.isRunning, isFalse);
          expect(cubit.state.mainDuration, const Duration(seconds: 2));
        });
      });

      test('reset goes back to zero and stops', () {
        _withCubit((cubit, async) {
          cubit.startTimer();
          async.elapse(const Duration(seconds: 4));
          cubit.resetTimer();
          async.elapse(const Duration(seconds: 2));

          expect(cubit.state.isRunning, isFalse);
          expect(cubit.state.mainDuration, Duration.zero);
        });
      });
    });

    group('count down', () {
      test('switching to count down loads the countdown start time', () {
        _withCubit((cubit, _) {
          cubit.setTimerMode(TimerMode.countDown);

          expect(cubit.state.timerMode, TimerMode.countDown);
          expect(cubit.state.mainDuration, const Duration(minutes: 5));
          expect(cubit.state.isRunning, isFalse);
        });
      });

      test('takes one second off per tick', () {
        _withCubit((cubit, async) {
          cubit.setTimerMode(TimerMode.countDown);
          cubit.startTimer();
          async.elapse(const Duration(seconds: 2));

          expect(
            cubit.state.mainDuration,
            const Duration(minutes: 4, seconds: 58),
          );
        });
      });

      test('stops by itself at zero and never goes negative', () {
        _withCubit((cubit, async) {
          cubit.setTimerMode(TimerMode.countDown);
          cubit.setCountdownStartTime(const Duration(seconds: 2));
          cubit.startTimer();

          async.elapse(const Duration(seconds: 2));
          expect(cubit.state.mainDuration, Duration.zero);

          async.elapse(const Duration(seconds: 3));
          expect(cubit.state.isRunning, isFalse);
          expect(cubit.state.mainDuration, Duration.zero);
        });
      });

      test('reset goes back to the countdown start time', () {
        _withCubit((cubit, async) {
          cubit.setTimerMode(TimerMode.countDown);
          cubit.startTimer();
          async.elapse(const Duration(seconds: 10));
          cubit.resetTimer();

          expect(cubit.state.mainDuration, const Duration(minutes: 5));
          expect(cubit.state.isRunning, isFalse);
        });
      });
    });

    group('setCountdownStartTime', () {
      test('also sets the displayed time when stopped', () {
        _withCubit((cubit, _) {
          cubit.setCountdownStartTime(const Duration(minutes: 2));

          expect(cubit.state.countdownStartTime, const Duration(minutes: 2));
          expect(cubit.state.mainDuration, const Duration(minutes: 2));
        });
      });

      test('leaves the running time alone while running', () {
        _withCubit((cubit, async) {
          cubit.setTimerMode(TimerMode.countDown);
          cubit.startTimer();
          async.elapse(const Duration(seconds: 1));
          cubit.setCountdownStartTime(const Duration(minutes: 2));

          expect(cubit.state.countdownStartTime, const Duration(minutes: 2));
          expect(
            cubit.state.mainDuration,
            const Duration(minutes: 4, seconds: 59),
          );
        });
      });
    });

    test('setTimerMode stops a running timer and clears checkpoints', () {
      _withCubit((cubit, async) {
        cubit.setCheckpointCount(3);
        cubit.createEvenCheckpoints();
        cubit.startTimer();
        async.elapse(const Duration(seconds: 2));

        cubit.setTimerMode(TimerMode.countDownEvenCheckpoints);
        async.elapse(const Duration(seconds: 2));

        expect(cubit.state.isRunning, isFalse);
        expect(cubit.state.initialCheckpointDurations, isEmpty);
        expect(cubit.state.mainDuration, const Duration(minutes: 5));
      });
    });

    test('reset clears checkpoints', () {
      _withCubit((cubit, _) {
        cubit.setCheckpointCount(3);
        cubit.createEvenCheckpoints();
        cubit.resetTimer();

        expect(cubit.state.initialCheckpointDurations, isEmpty);
      });
    });

    test('setCheckpointCount stores the count', () {
      _withCubit((cubit, _) {
        cubit.setCheckpointCount(7);

        expect(cubit.state.checkpointCount, 7);
      });
    });

    group('createEvenCheckpoints', () {
      List<Duration> checkpointsFor(int count, Duration total) {
        late List<Duration> result;
        _withCubit((cubit, _) {
          cubit.setCountdownStartTime(total);
          cubit.setCheckpointCount(count);
          cubit.createEvenCheckpoints();
          result = cubit.state.initialCheckpointDurations;
        });
        return result;
      }

      Duration s(int seconds) => Duration(seconds: seconds);

      test('creates none for one checkpoint or fewer', () {
        expect(checkpointsFor(1, s(300)), isEmpty);
        expect(checkpointsFor(0, s(300)), isEmpty);
      });

      test(
        'splits the countdown into equal parts, the main timer being last',
        () {
          expect(checkpointsFor(2, s(300)), [s(150)]);
          expect(checkpointsFor(4, s(300)), [s(75), s(150), s(225)]);
        },
      );

      test('rounds an uneven split down to whole seconds', () {
        expect(checkpointsFor(3, s(100)), [s(33), s(66)]);
      });

      test('handles the most checkpoints the picker allows', () {
        final checkpoints = checkpointsFor(20, s(300));

        expect(checkpoints, hasLength(19));
        expect(checkpoints.first, s(15));
        expect(checkpoints.last, s(285));
      });
    });

    test('close cancels a running timer', () {
      fakeAsync((async) {
        final cubit = TimerCubit()..startTimer();
        async.elapse(const Duration(seconds: 1));

        cubit.close();
        async.flushMicrotasks();

        expect(async.periodicTimerCount, 0);
        expect(cubit.isClosed, isTrue);
      });
    });
  });
}
