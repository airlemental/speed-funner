import 'package:equatable/equatable.dart';

enum TimerMode {
  countUp,
  countDown,
  countDownEvenCheckpoints,
  countDownRaggedCheckpoints
}

class TimerState extends Equatable {
  final TimerMode timerMode;
  final Duration mainDuration;
  final Duration countdownStartTime;
  final int checkpointCount;
  final bool isRunning;
  final List<Duration> initialCheckpointDurations;

  const TimerState({
    this.timerMode = TimerMode.countUp,
    this.mainDuration = Duration.zero,
    this.countdownStartTime = const Duration(minutes: 5),
    this.checkpointCount = 1,
    this.isRunning = false,
    this.initialCheckpointDurations = const [],
  });

  TimerState copyWith({
    TimerMode? timerMode,
    Duration? mainDuration,
    Duration? countdownStartTime,
    int? checkpointCount,
    bool? isRunning,
    List<Duration>? initialCheckpointDurations,
  }) {
    return TimerState(
      timerMode: timerMode ?? this.timerMode,
      mainDuration: mainDuration ?? this.mainDuration,
      countdownStartTime: countdownStartTime ?? this.countdownStartTime,
      checkpointCount: checkpointCount ?? this.checkpointCount,
      isRunning: isRunning ?? this.isRunning,
      initialCheckpointDurations: initialCheckpointDurations ?? this.initialCheckpointDurations,
    );
  }

  @override
  List<Object> get props => [
        timerMode,
        mainDuration,
        countdownStartTime,
        checkpointCount,
        isRunning,
        initialCheckpointDurations,
      ];
}