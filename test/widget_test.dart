import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_metric/models/personal_record.dart';
import 'package:muscle_metric/widgets/pr_celebration_dialog.dart';
import 'package:muscle_metric/widgets/stat_card.dart';

void main() {
  testWidgets('PRCelebrationDialog dismisses when tapping KEEP CRUSHING IT button', (WidgetTester tester) async {
    bool dismissed = false;
    final testPR = PersonalRecord(
      id: 'pr_1',
      exerciseName: 'Barbell Bench Press',
      recordType: 'heaviest_weight',
      value: 60.0,
      secondaryValue: 10,
      date: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => PRCelebrationDialog(
                      pr: testPR,
                      onDismiss: () {
                        dismissed = true;
                      },
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      ),
    );

    // Tap to show dialog
    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    // Verify dialog content is visible
    expect(find.text('NEW PERSONAL RECORD!'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    expect(find.text('KEEP CRUSHING IT'), findsOneWidget);

    // Tap "KEEP CRUSHING IT"
    await tester.tap(find.text('KEEP CRUSHING IT'));
    await tester.pumpAndSettle();

    // Verify dialog has been dismissed and callback called
    expect(dismissed, isTrue);
    expect(find.text('NEW PERSONAL RECORD!'), findsNothing);
  });

  testWidgets('PRCelebrationDialog dismisses when tapping close icon', (WidgetTester tester) async {
    bool dismissed = false;
    final testPR = PersonalRecord(
      id: 'pr_2',
      exerciseName: 'Barbell Squat',
      recordType: 'heaviest_weight',
      value: 100.0,
      secondaryValue: 5,
      date: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => PRCelebrationDialog(
                      pr: testPR,
                      onDismiss: () {
                        dismissed = true;
                      },
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      ),
    );

    // Tap to show dialog
    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    // Tap close icon
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Verify dialog dismissed
    expect(dismissed, isTrue);
    expect(find.text('NEW PERSONAL RECORD!'), findsNothing);
  });

  testWidgets('StatCard triggers onTap callback when tapped', (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatCard(
            title: 'Body Weight',
            value: '75.0 kg',
            icon: Icons.monitor_weight_outlined,
            onTap: () {
              tapped = true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('BODY WEIGHT'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
