import 'dart:async';

import 'package:day019_network_status/main.dart';
import 'package:day019_network_status/network_monitor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSource implements NetworkSource {
  FakeSource({bool broadcast = false})
      : controller = broadcast
            ? StreamController<LinkStatus>.broadcast(sync: true)
            : StreamController<LinkStatus>(sync: true);

  final StreamController<LinkStatus> controller;
  final pending = <Completer<LinkStatus>>[];

  @override
  Stream<LinkStatus> get changes => controller.stream;

  @override
  Future<LinkStatus> check() {
    final result = Completer<LinkStatus>();
    pending.add(result);
    return result.future;
  }

  void emit(LinkStatus status) => controller.add(status);
}

void main() {
  test('initial check populates state', () async {
    final source = FakeSource();
    final monitor = NetworkMonitor(source);
    expect(monitor.value, LinkStatus.unknown);
    source.pending.single.complete(LinkStatus.available);
    await Future<void>.delayed(Duration.zero);
    expect(monitor.value, LinkStatus.available);
    monitor.dispose();
    await source.controller.close();
  });

  test('new stream event wins over an old check; duplicates are ignored',
      () async {
    final source = FakeSource();
    final monitor = NetworkMonitor(source);
    var notifications = 0;
    monitor.addListener(() => notifications++);
    source.emit(LinkStatus.offline);
    source.emit(LinkStatus.offline);
    source.pending.single.complete(LinkStatus.available);
    await Future<void>.delayed(Duration.zero);
    expect(monitor.value, LinkStatus.offline);
    expect(notifications, 1);
    monitor.dispose();
    await source.controller.close();
  });

  test('refresh failure becomes unknown and a later check recovers', () async {
    final source = FakeSource();
    final monitor = NetworkMonitor(source);
    source.pending.single.completeError(StateError('unavailable'));
    await Future<void>.delayed(Duration.zero);
    expect(monitor.value, LinkStatus.unknown);
    final refresh = monitor.refresh();
    source.pending.last.complete(LinkStatus.available);
    await refresh;
    expect(monitor.value, LinkStatus.available);
    monitor.dispose();
    await source.controller.close();
  });

  test('dispose cancels the subscription and ignores late completion', () async {
    final source = FakeSource();
    final monitor = NetworkMonitor(source);
    monitor.dispose();
    source.pending.single.complete(LinkStatus.available);
    await Future<void>.delayed(Duration.zero);
    expect(source.controller.hasListener, isFalse);
    expect(monitor.value, LinkStatus.unknown);
    await source.controller.close();
  });

  testWidgets('offline banner preserves content and disappears on recovery',
      (tester) async {
    // Use a broadcast event source for the UI test. After the last listener
    // cancels, closing it does not depend on a single-subscription done event.
    final source = FakeSource(broadcast: true);
    await tester.pumpWidget(DemoApp(source: source));
    source.pending.single.complete(LinkStatus.available);
    await tester.pumpAndSettle();
    expect(find.text('Network available'), findsOneWidget);
    source.emit(LinkStatus.offline);
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('No network connection. Showing cached content.'),
        findsOneWidget);
    expect(find.text('Flutter daily tips'), findsOneWidget);
    source.emit(LinkStatus.available);
    await tester.pumpAndSettle();
    expect(find.text('Network available'), findsOneWidget);
    expect(find.text('Offline'), findsNothing);
    expect(find.text('No network connection. Showing cached content.'),
        findsNothing);
    expect(find.text('Flutter daily tips'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(source.controller.hasListener, isFalse);

    // Widget tests run in FakeAsync. Drive cleanup microtasks with pump
    // rather than waiting indefinitely for the controller's done future.
    var closed = false;
    unawaited(source.controller.close().then<void>((_) {
      closed = true;
    }));
    await tester.pump();
    expect(closed, isTrue, reason: 'The fake network stream must close');
  });
}
