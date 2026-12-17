import 'package:day009_form_validation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('invalid submission shows errors and is not accepted',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(540, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Validate & submit'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(4));
    expect(find.text('Status: Invalid'), findsOneWidget);
    expect(find.text('Accepted submissions: 0'), findsOneWidget);
  });

  testWidgets('correcting invalid inputs allows a real form submission',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(540, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DemoApp());
    await tester.enterText(find.byKey(const ValueKey('name')), 'Demo');
    await tester.enterText(find.byKey(const ValueKey('email')), 'bad');
    await tester.enterText(find.byKey(const ValueKey('phone')), '19900000000');
    await tester.enterText(find.byKey(const ValueKey('password')), 'Demo1234');
    await tester.ensureVisible(find.text('Validate & submit'));
    await tester.tap(find.text('Validate & submit'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email'), findsOneWidget);
    expect(find.text('Accepted submissions: 0'), findsOneWidget);
    await tester.enterText(
        find.byKey(const ValueKey('email')), 'demo@example.com');
    await tester.ensureVisible(find.text('Validate & submit'));
    await tester.tap(find.text('Validate & submit'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email'), findsNothing);
    expect(find.text('Status: Valid'), findsOneWidget);
    expect(find.text('Accepted submissions: 1'), findsOneWidget);
  });
}
