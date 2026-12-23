import 'package:flutter/material.dart';
import 'package:speed_funner/screens/timer_style.dart';
import 'package:speed_funner/theme/timer_theme.dart';

class CheckpointTimer extends StatelessWidget {
  final String title;
  final Duration duration;

  const CheckpointTimer({
    super.key,
    required this.title,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpired = duration.inSeconds <= 0;
    final timerTheme = theme.extension<TimerTheme>()!;

    // Determine which theme to use based on the remaining time
    TimerStyle timerStyle;
    if (isExpired) {
      timerStyle = timerTheme.warning!;
    } else if (duration.inSeconds < 31) {
      timerStyle = timerTheme.warning!;
    } else if (duration.inSeconds < 61) {
      timerStyle = timerTheme.caution!;
    } else {
      timerStyle = timerTheme.normal!;
    }

    final mainTimerStyle = theme.textTheme.headlineLarge;
    final checkpointStyle = mainTimerStyle?.copyWith(
      fontSize: (mainTimerStyle.fontSize ?? 48) * 0.6,
    );

    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 5),
          decoration: BoxDecoration(
            border: Border.all(
              color: timerStyle.borderColor ?? theme.colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                hours,
                style: checkpointStyle?.copyWith(color: timerStyle.numberColor),
              ),
              Text(
                minutes,
                style: checkpointStyle?.copyWith(color: timerStyle.numberColor),
              ),
              Text(
                seconds,
                style: checkpointStyle?.copyWith(color: timerStyle.numberColor),
              ),
            ],
          ),
        ),
        Positioned(
          left: 12,
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            color: theme.scaffoldBackgroundColor,
            child: Text(
              isExpired ? 'EXPIRED' : title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: timerStyle.labelColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
