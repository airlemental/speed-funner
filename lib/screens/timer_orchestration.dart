import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speed_funner/screens/timer_cubit.dart';
import 'package:speed_funner/screens/timer_state.dart';

import '../widgets/timer_display.dart';
import '../widgets/checkpoint_confirmation_dialog.dart';
import '../widgets/checkpoint_timer.dart';

class TimerOrchestration extends StatefulWidget {
  final Function(ThemeMode) onThemeModeChanged;

  const TimerOrchestration({super.key, required this.onThemeModeChanged});

  @override
  State<TimerOrchestration> createState() => _TimerOrchestrationState();
}

class _TimerOrchestrationState extends State<TimerOrchestration> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showSetTimerDialog() {
    final cubit = context.read<TimerCubit>();
    final initialDuration = cubit.state.countdownStartTime;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        Duration tempDuration = initialDuration;
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Expanded(
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hms,
                  initialTimerDuration: initialDuration,
                  onTimerDurationChanged: (Duration newDuration) {
                    tempDuration = newDuration;
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      cubit.setCountdownStartTime(tempDuration);
                      Navigator.of(context).pop();
                    },
                    child: const Text('Set Timer'),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSetCheckpointsDialog() {
    final cubit = context.read<TimerCubit>();
    final initialCount = cubit.state.checkpointCount;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        int tempCount = initialCount;
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 32.0,
                  scrollController: FixedExtentScrollController(
                    initialItem: initialCount - 1,
                  ),
                  onSelectedItemChanged: (int index) {
                    tempCount = index + 1;
                  },
                  children: List<Widget>.generate(20, (int index) {
                    return Center(child: Text('${index + 1}'));
                  }),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      cubit.setCheckpointCount(tempCount);
                      Navigator.of(context).pop();
                      _showConfirmationDialog();
                    },
                    child: const Text('Set Checkpoints'),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showConfirmationDialog() {
    final cubit = context.read<TimerCubit>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CheckpointConfirmationDialog(
          totalDuration: cubit.state.countdownStartTime,
          checkpointCount: cubit.state.checkpointCount,
          onCreate: () {
            cubit.createEvenCheckpoints();
            // After checkpoints are created, scroll to the bottom of the list.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              }
            });
          },
        );
      },
    );
  }

  Widget _buildTwoLineButton({
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
    required String value,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: Theme.of(context).textTheme.bodyMedium,
        alignment: Alignment.center,
      ),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                // Use Flexible to prevent overflow if the value is long
                Flexible(child: Text(value, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.light_mode_outlined),
          onPressed: () => widget.onThemeModeChanged(ThemeMode.light),
          tooltip: 'Set Light Theme',
        ),
        title: const Text('Speed Run Timer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode_outlined),
            onPressed: () => widget.onThemeModeChanged(ThemeMode.dark),
            tooltip: 'Set Dark Theme',
          ),
        ],
      ),
      body: BlocBuilder<TimerCubit, TimerState>(
        builder: (context, state) {
          // Determine the label for the main timer
          String? mainTimerLabel;
          if (state.timerMode == TimerMode.countDown) {
            mainTimerLabel = 'Finish Line';
          } else if (state.timerMode == TimerMode.countDownEvenCheckpoints ||
              state.timerMode == TimerMode.countDownRaggedCheckpoints) {
            mainTimerLabel = 'Final Checkpoint - Finish Line';
          }

          final cubit = context.read<TimerCubit>();
          return Column(
            children: [
              Padding(
                // preferred padding
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 10), // preferred height
                    Center(
                      child: TimerDisplay(
                        duration: state.mainDuration,
                        overrideLabel: mainTimerLabel,
                      ),
                    ),
                    const SizedBox(height: 10), // preferred height
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            if (state.isRunning) {
                              cubit.stopTimer();
                            } else {
                              // If creating checkpoints, do that before starting
                              cubit.startTimer();
                            }
                          },
                          icon: Icon(
                            state.isRunning ? Icons.pause : Icons.play_arrow,
                          ),
                          label: Text(state.isRunning ? 'Stop' : 'Start'),
                        ),
                        ElevatedButton.icon(
                          onPressed: cubit.resetTimer,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: (state.initialCheckpointDurations.isNotEmpty)
                    ? ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: state.initialCheckpointDurations.length,
                        itemBuilder: (context, index) {
                          // Invert the index to display Checkpoint N at the top and 1 at the bottom.
                          final reversedIndex =
                              state.initialCheckpointDurations.length -
                              1 -
                              index;

                          // Calculate the current duration for this checkpoint
                          final initialSeconds = state
                              .initialCheckpointDurations[reversedIndex]
                              .inSeconds;
                          final elapsedSeconds =
                              state.countdownStartTime.inSeconds -
                              state.mainDuration.inSeconds;
                          final currentSeconds =
                              initialSeconds - elapsedSeconds;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: CheckpointTimer(
                              title: 'Checkpoint ${reversedIndex + 1}',
                              duration: Duration(
                                seconds: currentSeconds > 0
                                    ? currentSeconds
                                    : 0,
                              ),
                            ),
                          );
                        },
                      )
                    : const SizedBox.shrink(), // Show nothing if no checkpoints
              ),
              // This SafeArea ensures the controls are not obscured by system UI
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  color: Theme.of(context).colorScheme.surface,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<TimerMode>(
                        isExpanded: true,
                        // Do NOT use value because it is deprecated. The state handles the viewed value.
                        initialValue: state.timerMode,
                        decoration: const InputDecoration(
                          labelText: 'Timer Mode',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: TimerMode.countUp,
                            child: Text('Count up from zero'),
                          ),
                          DropdownMenuItem(
                            value: TimerMode.countDown,
                            child: Text('Count down from set time'),
                          ),
                          DropdownMenuItem(
                            value: TimerMode.countDownEvenCheckpoints,
                            child: Text('Count down through Even Checkpoints'),
                          ),
                          DropdownMenuItem(
                            value: TimerMode.countDownRaggedCheckpoints,
                            child: Text(
                              'Count down through Ragged Checkpoints',
                            ),
                          ),
                        ],
                        onChanged: (TimerMode? newValue) {
                          if (newValue != null) {
                            cubit.setTimerMode(newValue);
                          }
                        },
                      ),
                      if (state.timerMode != TimerMode.countUp) ...[
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child:
                                  (state.timerMode ==
                                          TimerMode.countDownEvenCheckpoints ||
                                      state.timerMode ==
                                          TimerMode.countDownRaggedCheckpoints)
                                  ? _buildTwoLineButton(
                                      onPressed: _showSetTimerDialog,
                                      label: 'Set Countdown',
                                      icon: Icons.timer_outlined,
                                      value: TimerDisplay.formatDuration(
                                        state.countdownStartTime,
                                      ),
                                    )
                                  : OutlinedButton.icon(
                                      icon: const Icon(Icons.timer_outlined),
                                      label: Text(
                                        'Set Countdown: ${TimerDisplay.formatDuration(state.countdownStartTime)}',
                                      ),
                                      onPressed: _showSetTimerDialog,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      ),
                                    ),
                            ),
                            if (state.timerMode ==
                                    TimerMode.countDownEvenCheckpoints ||
                                state.timerMode ==
                                    TimerMode.countDownRaggedCheckpoints) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildTwoLineButton(
                                  onPressed: _showSetCheckpointsDialog,
                                  label: 'Checkpoints',
                                  icon: Icons.flag_outlined,
                                  value: '${state.checkpointCount}',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
