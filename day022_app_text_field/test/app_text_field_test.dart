import 'package:day022_app_text_field/app_text_field.dart';
import 'package:day022_app_text_field/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 320, child: child))),
    );

Finder field(Key key) => find.descendant(
      of: find.byKey(key),
      matching: find.byType(TextField),
    );

void main() {
  testWidgets('clear button follows controller and calls onChanged once',
      (tester) async {
    final controller = TextEditingController();
    final changes = <String>[];
    await tester.pumpWidget(host(AppTextField(
      controller: controller,
      label: 'Name',
      onChanged: changes.add,
    )));
    expect(find.byTooltip('Clear text'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Flutter');
    await tester.pumpAndSettle();
    expect(controller.text, 'Flutter');
    expect(changes.last, 'Flutter');
    changes.clear();
    await tester.tap(find.byTooltip('Clear text'));
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    expect(changes, ['']);
    expect(find.byTooltip('Clear text'), findsNothing);
    controller.text = 'External';
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear text'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('password toggles visibility without changing the input',
      (tester) async {
    final controller = TextEditingController(text: 'Demo1234');
    await tester.pumpWidget(host(AppTextField(
      controller: controller,
      label: 'Password',
      password: true,
    )));
    TextField input() => tester.widget<TextField>(find.byType(TextField));
    expect(input().obscureText, isTrue);
    expect(input().autocorrect, isFalse);
    expect(input().enableSuggestions, isFalse);
    expect(find.byTooltip('Clear text'), findsNothing);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(input().obscureText, isFalse);
    expect(controller.text, 'Demo1234');
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(input().obscureText, isTrue);
    expect(controller.text, 'Demo1234');
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('read-only and disabled fields have no editing actions',
      (tester) async {
    final controller = TextEditingController(text: 'Locked');
    await tester.pumpWidget(host(AppTextField(
      controller: controller,
      label: 'Read only',
      readOnly: true,
    )));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    expect(find.byTooltip('Clear text'), findsNothing);
    await tester.pumpWidget(host(AppTextField(
      controller: controller,
      label: 'Disabled',
      enabled: false,
      password: true,
    )));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(find.byTooltip('Show password'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('changing controller updates the clear action', (tester) async {
    final first = TextEditingController(text: 'First');
    final second = TextEditingController();
    Widget example(TextEditingController controller) => host(
          AppTextField(controller: controller, label: 'Name'),
        );
    await tester.pumpWidget(example(first));
    expect(find.byTooltip('Clear text'), findsOneWidget);
    await tester.pumpWidget(example(second));
    expect(find.byTooltip('Clear text'), findsNothing);
    first.text = 'Ignored';
    await tester.pump();
    expect(find.byTooltip('Clear text'), findsNothing);
    second.text = 'Second';
    await tester.pump();
    expect(find.byTooltip('Clear text'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    first.dispose();
    second.dispose();
  });

  testWidgets('demo rejects empty input then accepts corrected input',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Validate form'));
    await tester.pumpAndSettle();
    expect(find.text('Status: invalid'), findsOneWidget);
    expect(find.text('Enter a display name'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(find.text('Local validations: 0'), findsOneWidget);
    await tester.enterText(field(const Key('name')), 'Flutter');
    await tester.enterText(field(const Key('password')), 'Demo1234');
    await tester.tap(find.text('Validate form'));
    await tester.pumpAndSettle();
    expect(find.text('Status: valid'), findsOneWidget);
    expect(find.text('Local validations: 1'), findsOneWidget);
    expect(find.text('Enter a display name'), findsNothing);
    expect(find.text('Use at least 8 characters'), findsNothing);
  });
}
