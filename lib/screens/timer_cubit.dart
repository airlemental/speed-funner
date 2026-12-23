import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'timer_state.dart';

class TimerCubit extends Cubit<TimerState> {
  Timer? _timer;

  TimerCubit() : super(const TimerState());

  void setTimerMode(TimerMode mode) {
    stopTimer();
    emit(state.copyWith(timerMode: mode));
    resetTimer();
  }

  void setCountdownStartTime(Duration newDuration) {
    emit(state.copyWith(countdownStartTime: newDuration));
    if (!state.isRunning) {
      emit(state.copyWith(mainDuration: newDuration));
    }
  }

  void setCheckpointCount(int count) {
    emit(state.copyWith(checkpointCount: count));
  }

  void startTimer() {
    if (state.isRunning) return;

    emit(state.copyWith(isRunning: true));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.timerMode == TimerMode.countUp) {
        final newDuration = Duration(seconds: state.mainDuration.inSeconds + 1);
        emit(state.copyWith(mainDuration: newDuration));
      } else {
        // Decrement all timers at once
        final newMainSeconds = state.mainDuration.inSeconds - 1;

        if (newMainSeconds < 0) {
          stopTimer();
        } else {
          emit(state.copyWith(mainDuration: Duration(seconds: newMainSeconds)));
        }
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();
    emit(state.copyWith(isRunning: false));
  }

  void resetTimer() {
    stopTimer();
    final newDuration = state.timerMode == TimerMode.countUp
        ? Duration.zero
        : state.countdownStartTime;
    // Also clear the checkpoints
    emit(
      state.copyWith(mainDuration: newDuration, initialCheckpointDurations: []),
    );
  }

  void createEvenCheckpoints() {
    final totalSeconds = state.countdownStartTime.inSeconds;
    final count = state.checkpointCount;
    // We create N-1 timers in the list, as the main timer is the Nth.
    if (count <= 1) {
      emit(state.copyWith(initialCheckpointDurations: []));
      return;
    }

    final interval = (totalSeconds / count).floor();
    List<Duration> checkpointDurations = [];
    for (int i = 0; i < count - 1; i++) {
      checkpointDurations.add(Duration(seconds: (i + 1) * interval));
    }
    emit(state.copyWith(initialCheckpointDurations: checkpointDurations));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
