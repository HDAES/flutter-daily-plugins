import 'package:day005_verification_countdown/countdown_controller.dart';
import 'package:day005_verification_countdown/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('start is synchronous and duplicate starts are rejected', (tester) async {
    final controller = CountdownController(now: () => DateTime(2026));
    expect(controller.remaining, 0);
    expect(controller.start(), isTrue);
    expect(controller.remaining, 60);
    expect(controller.isRunning, isTrue);
    expect(controller.start(), isFalse);
    controller.dispose();
    // This test explicitly disposes to cancel pending fake timers.
  });

  testWidgets('deadline catches up after elapsed time and unlocks', (tester) async {
    var now = DateTime(2026);
    final controller = CountdownController(seconds: 4, now: () => now);
    try {
      expect(controller.start(), isTrue);
      now = now.add(const Duration(milliseconds: 1100));
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.remaining, 3);
      now = now.add(const Duration(seconds: 10));
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.remaining, 0);
      expect(controller.isRunning, isFalse);
      expect(controller.start(), isTrue);
      expect(controller.remaining, 4);
    } finally {
      controller.dispose();
    }
  });

  testWidgets('disposed controller cancels timer and rejects new starts', (tester) async {
    var now = DateTime(2026);
    final controller = CountdownController(seconds: 4, now: () => now);
    var notifications = 0;
    controller.addListener(() => notifications++);
    controller.start();
    controller.dispose();
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 10));
    expect(notifications, 1);
    expect(controller.start(), isFalse);
  });

  testWidgets('button disables immediately and recovers for resend', (tester) async {
    var now = DateTime(2026);
    await tester.pumpWidget(MaterialApp(home: DemoPage(now: () => now)));
    final button = find.byType(FilledButton);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text('发送次数 / Sends: 1'), findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.text('4s 后重发'), findsOneWidget);
    now = now.add(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await tester.pump();
    expect(find.text('发送次数 / Sends: 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('removing page during cooldown leaves no pending timer', (tester) async {
    await tester.pumpWidget(MaterialApp(home: DemoPage(now: () => DateTime(2026))));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 8));
    expect(tester.takeException(), isNull);
  });
}
