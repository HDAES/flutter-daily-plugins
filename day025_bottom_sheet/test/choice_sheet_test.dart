import 'package:day025_bottom_sheet/choice_sheet.dart';
import 'package:day025_bottom_sheet/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openSheet(WidgetTester tester) async {
  await tester.tap(find.text('Choose sort order'));
  await tester.pumpAndSettle();
  expect(find.text('Sort articles'), findsOneWidget);
}

void main() {
  testWidgets('select returns typed value and reopens with current selection',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openSheet(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Most popular'));
    await tester.pumpAndSettle();
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('Applied'), findsOneWidget);
    await openSheet(tester);
    final tile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Most popular'));
    expect(tile.selected, isTrue);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('Dismissed'), findsOneWidget);
  });

  testWidgets('barrier dismissal preserves selection', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openSheet(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Newest first'), findsOneWidget);
    expect(find.text('Dismissed'), findsOneWidget);
  });

  testWidgets('back dismissal preserves selection', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await openSheet(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Newest first'), findsOneWidget);
    expect(find.text('Dismissed'), findsOneWidget);
  });

  testWidgets('long choices scroll and dismissal policy blocks barrier',
      (tester) async {
    int? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return TextButton(
            onPressed: () async {
              result = await showChoiceSheet<int>(
                context,
                title: 'Choose number',
                choices: List.generate(30, (i) => SheetChoice(i, 'Item $i')),
                isDismissible: false,
                enableDrag: false,
              );
            },
            child: const Text('Open'),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Choose number'), findsOneWidget);
    await tester.ensureVisible(find.text('Item 29'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item 29'));
    await tester.pumpAndSettle();
    expect(result, 29);
    expect(find.text('Choose number'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
