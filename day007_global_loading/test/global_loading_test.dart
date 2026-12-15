import 'dart:async';

import 'package:day007_global_loading/global_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns value and clears loading on success', () async {
    final loading = GlobalLoading();
    final gate = Completer<int>();
    final result = loading.run(() => gate.future);
    expect(loading.isLoading, isTrue);
    gate.complete(42);
    expect(await result, 42);
    expect(loading.pending, 0);
    loading.dispose();
  });

  test('propagates error and clears loading', () async {
    final loading = GlobalLoading();
    final error = StateError('failure');
    await expectLater(loading.run<int>(() async => throw error),
        throwsA(same(error)));
    expect(loading.isLoading, isFalse);
    loading.dispose();
  });

  test('synchronous callback failure clears loading', () async {
    final loading = GlobalLoading();
    await expectLater(loading.run<int>(() => throw StateError('failure')),
        throwsStateError);
    expect(loading.pending, 0);
    loading.dispose();
  });

  test('overlapping operations keep overlay active until both finish', () async {
    final loading = GlobalLoading();
    final a = Completer<void>();
    final b = Completer<void>();
    final first = loading.run(() => a.future);
    final second = loading.run(() => b.future);
    expect(loading.pending, 2);
    a.complete();
    await first;
    expect(loading.pending, 1);
    expect(loading.isLoading, isTrue);
    b.complete();
    await second;
    expect(loading.isLoading, isFalse);
    loading.dispose();
  });

  testWidgets('overlay blocks pointer input and restores it after completion',
      (tester) async {
    final loading = GlobalLoading();
    final gate = Completer<void>();
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) =>
          LoadingOverlay(controller: loading, child: child!),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: TextButton(onPressed: () => taps++, child: const Text('Tap')),
        ),
      ),
    ));
    final loadingBarrier = find.byWidgetPredicate(
      (widget) =>
          widget is ModalBarrier &&
          !widget.dismissible &&
          widget.color == Colors.black54,
      description: 'global loading barrier',
    );
    expect(loadingBarrier, findsNothing);
    final button = find.text('Tap');
    final position = tester.getCenter(button);
    final work = loading.run(() => gate.future);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(loadingBarrier, findsOneWidget);
    await tester.tapAt(position);
    expect(taps, 0);
    gate.complete();
    await work;
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(loadingBarrier, findsNothing);
    await tester.tap(button);
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    loading.dispose();
  });
}
