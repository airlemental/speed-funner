import 'package:flutter/material.dart';

class CheckpointConfirmationDialog extends StatelessWidget {
  final Duration totalDuration;
  final int checkpointCount;
  final VoidCallback onCreate;

  const CheckpointConfirmationDialog({
    super.key,
    required this.totalDuration,
    required this.checkpointCount,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (checkpointCount <= 1) {
      // This case should ideally not happen if triggered from UI, but it's good practice.
      return AlertDialog(
        title: const Text('No Checkpoints to Create'),
        content: const Text(
          'You need to select more than one checkpoint to create additional timers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    }

    final int additionalCheckpoints = checkpointCount - 1;
    final double intervalSeconds = totalDuration.inSeconds / checkpointCount;
    final String intervalMinutes = (intervalSeconds / 60).toStringAsFixed(2);

    return AlertDialog(
      title: const Text('Confirm Checkpoints'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total Countdown: ${totalDuration.inMinutes} minutes'),
          Text('Checkpoints: $checkpointCount'),
          const SizedBox(height: 16),
          Text(
            'This will create $additionalCheckpoints additional checkpoint timer(s) approximately $intervalMinutes minute(s) apart.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            onCreate();
            Navigator.of(context).pop();
          },
          child: const Text('Create Now?'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel?'),
        ),
      ],
    );
  }
}
