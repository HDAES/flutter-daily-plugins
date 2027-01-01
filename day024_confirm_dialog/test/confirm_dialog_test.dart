import 'package:day024_confirm_dialog/confirm_dialog.dart';
import 'package:day024_confirm_dialog/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openDialog(WidgetTester tester) async {
  await tester.tap(find.text('Delete draft'));
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsOneWidget);
}

void main() {
  testWidgets('cancel does not delete; confirm increments exactly once',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Deleted items: 0'), findsOneWidget);
    await openDialog(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Deleted items: 1'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('barrier dismissal returns null without deleting',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openDialog(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Dismissed'), findsOneWidget);
    expect(find.text('Deleted items: 0'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('default dialog blocks barrier tap and returns typed result',
      (tester) async {
    bool? result;
    var finished = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return TextButton(
            onPressed: () async {
              result = await showConfirmDialog(
                context,
                title: 'Continue?',
                message: 'Choose an action.',
                confirmText: 'Proceed',
                cancelText: 'Go back',
              );
              finished = true;
            },
            child: const Text('Open'),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(790, 10));
    await tester.pumpAndSettle();
    expect(finished, isFalse);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
    expect(result, isTrue);
  });

  testWidgets('route back returns null and never deletes', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openDialog(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Dismissed'), findsOneWidget);
    expect(find.text('Deleted items: 0'), findsOneWidget);
  });
}
