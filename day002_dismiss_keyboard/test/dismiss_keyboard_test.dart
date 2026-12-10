import 'package:day002_dismiss_keyboard/dismiss_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({
  required FocusNode first,
  required FocusNode second,
  required TextEditingController controller,
  required VoidCallback onButton,
}) {
  return MaterialApp(
    home: Scaffold(
      body: DismissKeyboard(
        child: Column(
          children: [
            TextField(
              key: const ValueKey('first'),
              focusNode: first,
              controller: controller,
            ),
            TextField(key: const ValueKey('second'), focusNode: second),
            TextButton(onPressed: onButton, child: const Text('Action')),
            const Expanded(
              child: SizedBox.expand(key: ValueKey('blank')),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  late FocusNode first;
  late FocusNode second;
  late TextEditingController controller;

  setUp(() {
    first = FocusNode();
    second = FocusNode();
    controller = TextEditingController();
  });

  tearDown(() {
    first.dispose();
    second.dispose();
    controller.dispose();
  });

  Future<void> mount(WidgetTester tester, {VoidCallback? onButton}) async {
    await tester.pumpWidget(host(
      first: first,
      second: second,
      controller: controller,
      onButton: onButton ?? () {},
    ));
  }

  testWidgets('blank tap dismisses keyboard and preserves text', (tester) async {
    await mount(tester);
    await tester.enterText(find.byKey(const ValueKey('first')), 'Flutter');
    await tester.pump();
    expect(first.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byKey(const ValueKey('blank')));
    await tester.pumpAndSettle();

    expect(first.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(controller.text, 'Flutter');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tapping a second input switches focus', (tester) async {
    await mount(tester);
    await tester.tap(find.byKey(const ValueKey('first')));
    await tester.pumpAndSettle();
    expect(first.hasFocus, isTrue);

    await tester.tap(find.byKey(const ValueKey('second')));
    await tester.pumpAndSettle();
    expect(first.hasFocus, isFalse);
    expect(second.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('child button still receives tap', (tester) async {
    var calls = 0;
    await mount(tester, onButton: () => calls++);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tapping blank without input focus is safe', (tester) async {
    await mount(tester);
    await tester.tap(find.byKey(const ValueKey('blank')));
    await tester.pumpAndSettle();
    expect(first.hasFocus, isFalse);
    expect(second.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
