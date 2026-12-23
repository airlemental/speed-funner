import 'package:flutter/material.dart';
import 'package:speed_funner/screens/timer_style.dart';
import 'package:speed_funner/theme/timer_theme.dart';

class TimerDisplay extends StatelessWidget {
  const TimerDisplay({super.key, required this.duration, this.overrideLabel});

  final Duration duration;
  final String? overrideLabel;

  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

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

    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8.0),
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          decoration: BoxDecoration(
            border: Border.all(
              color: timerStyle.borderColor ?? theme.colorScheme.outline,
              width: 1.0,
            ),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTimePart(
                context,
                label: 'Hours',
                value: hours,
                color: timerStyle.numberColor,
              ),
              _buildTimePart(
                context,
                label: 'Minutes',
                value: minutes,
                color: timerStyle.numberColor,
              ),
              _buildTimePart(
                context,
                label: 'Seconds',
                value: seconds,
                color: timerStyle.numberColor,
              ),
            ],
          ),
        ),
        if (overrideLabel != null)
          Positioned(
            left: 12,
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: theme.scaffoldBackgroundColor,
              child: Text(
                isExpired ? 'EXPIRED' : (overrideLabel ?? ''),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: timerStyle.labelColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTimePart(
    BuildContext context, {
    required String label,
    required String value,
    Color? color,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.titleMedium?.copyWith(color: color)),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
