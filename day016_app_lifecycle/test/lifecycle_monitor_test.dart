import 'package:day016_app_lifecycle/lifecycle_monitor.dart';
import 'package:day016_app_lifecycle/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  void change(AppLifecycleState state) {
    binding.handleAppLifecycleStateChanged(state);
  }

  testWidgets('tracks transitions and only counts returns to resumed',
      (tester) async {
    change(AppLifecycleState.resumed);
    final monitor = LifecycleMonitor(binding: binding);
    try {
      expect(monitor.isActive, isTrue);
      expect(monitor.resumeCount, 0);
      change(AppLifecycleState.inactive);
      expect(monitor.isActive, isFalse);
      change(AppLifecycleState.hidden);
      change(AppLifecycleState.paused);
      change(AppLifecycleState.hidden);
      change(AppLifecycleState.inactive);
      change(AppLifecycleState.resumed);
      change(AppLifecycleState.resumed);
      expect(monitor.resumeCount, 1);
      expect(monitor.eventCount, 6);
      expect(monitor.history.last, AppLifecycleState.resumed);
    } finally {
      monitor.dispose();
      change(AppLifecycleState.resumed);
    }
  });

  testWidgets('keeps bounded read-only history and stops after dispose',
      (tester) async {
    change(AppLifecycleState.resumed);
    final monitor = LifecycleMonitor(binding: binding);
    for (var i = 0; i < 5; i++) {
      change(AppLifecycleState.inactive);
      change(AppLifecycleState.resumed);
    }
    expect(monitor.history, hasLength(8));
    expect(() => monitor.history.clear(), throwsUnsupportedError);
    expect(monitor.resumeCount, 5);
    monitor.dispose();
    change(AppLifecycleState.inactive);
    expect(monitor.state, AppLifecycleState.resumed);
    change(AppLifecycleState.resumed);
  });

  testWidgets('demo updates foreground status and removes listener on unmount',
      (tester) async {
    change(AppLifecycleState.resumed);
    await tester.pumpWidget(const DemoApp());
    expect(find.text('Foreground work enabled'), findsOneWidget);
    change(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('Foreground work suspended'), findsOneWidget);
    change(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Returns to active: 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    change(AppLifecycleState.inactive);
    change(AppLifecycleState.resumed);
    expect(tester.takeException(), isNull);
  });
}
