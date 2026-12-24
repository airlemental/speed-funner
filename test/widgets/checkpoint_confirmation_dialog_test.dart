import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_funner/widgets/checkpoint_confirmation_dialog.dart';

/// Opens the dialog from a button, so closing it can be checked.
Future<void> _open(
  WidgetTester tester, {
  required int checkpointCount,
  Duration totalDuration = const Duration(minutes: 5),
  VoidCallback? onCreate,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => CheckpointConfirmationDialog(
              totalDuration: totalDuration,
              checkpointCount: checkpointCount,
              onCreate: onCreate ?? () {},
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('CheckpointConfirmationDialog', () {
    testWidgets('summarizes the split it will create', (tester) async {
      await _open(tester, checkpointCount: 4);

      expect(find.text('Confirm Checkpoints'), findsOneWidget);
      expect(find.text('Total Countdown: 5 minutes'), findsOneWidget);
      expect(find.text('Checkpoints: 4'), findsOneWidget);
      expect(
        find.text(
          'This will create 3 additional checkpoint timer(s) '
          'approximately 1.25 minute(s) apart.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Create Now? runs onCreate and closes', (tester) async {
      var created = 0;
      await _open(tester, checkpointCount: 3, onCreate: () => created++);

      await tester.tap(find.text('Create Now?'));
      await tester.pumpAndSettle();

      expect(created, 1);
      expect(find.byType(CheckpointConfirmationDialog), findsNothing);
    });

    testWidgets('Cancel? closes without creating', (tester) async {
      var created = 0;
      await _open(tester, checkpointCount: 3, onCreate: () => created++);

      await tester.tap(find.text('Cancel?'));
      await tester.pumpAndSettle();

      expect(created, 0);
      expect(find.byType(CheckpointConfirmationDialog), findsNothing);
    });

    testWidgets('explains that one checkpoint creates nothing', (tester) async {
      var created = 0;
      await _open(tester, checkpointCount: 1, onCreate: () => created++);

      expect(find.text('No Checkpoints to Create'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(created, 0);
      expect(find.byType(CheckpointConfirmationDialog), findsNothing);
    });
  });
}
