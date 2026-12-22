import 'dart:async';

import 'package:day014_request_retry/main.dart';
import 'package:day014_request_retry/request_with_retry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('first success returns immediately without retry', () async {
    var calls = 0;
    expect(await requestWithRetry(() async => ++calls), 1);
    expect(calls, 1);
  });

  test('unrelated errors propagate unchanged', () async {
    final problem = StateError('not retryable');
    var calls = 0;
    await expectLater(
      requestWithRetry<int>(() async {
        calls++;
        throw problem;
      }),
      throwsA(same(problem)),
    );
    expect(calls, 1);
  });

  test('invalid settings fail before the request starts', () async {
    var calls = 0;
    Future<int> run() async => ++calls;
    await expectLater(requestWithRetry(run, maxRetries: -1), throwsArgumentError);
    await expectLater(
      requestWithRetry(run, timeout: Duration.zero),
      throwsArgumentError,
    );
    expect(calls, 0);
  });

  test('zero retries preserves the first timeout', () async {
    final error = TimeoutException('too slow');
    await expectLater(
      requestWithRetry<int>(() => throw error, maxRetries: 0),
      throwsA(same(error)),
    );
  });

  testWidgets('late responses are ignored and backoff doubles', (tester) async {
    final requests = <Completer<int>>[];
    final delays = <Duration>[];
    final result = requestWithRetry<int>(
      () {
        final request = Completer<int>();
        requests.add(request);
        return request.future;
      },
      timeout: const Duration(milliseconds: 100),
      onRetry: delays.add,
    );
    await tester.pump(const Duration(milliseconds: 100));
    requests.first.complete(99);
    await tester.pump(const Duration(milliseconds: 499));
    expect(requests, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(requests, hasLength(2));
    await tester.pump(const Duration(milliseconds: 100));
    requests[1].complete(88);
    await tester.pump(const Duration(milliseconds: 999));
    expect(requests, hasLength(2));
    await tester.pump(const Duration(milliseconds: 1));
    expect(requests, hasLength(3));
    requests.last.complete(42);
    await tester.pump();
    expect(await result, 42);
    expect(delays, const [
      Duration(milliseconds: 500),
      Duration(seconds: 1),
    ]);
  });

  for (final recover in [true, false]) {
    testWidgets('demo ends in ${recover ? "success" : "failure"} after 3 calls',
        (tester) async {
      await tester.pumpWidget(const DemoApp());
      await tester.tap(find.text(
        recover ? 'Succeed on attempt 3' : 'Always time out',
      ));
      await tester.pump();
      expect(find.text('Requesting'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Waiting'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.textContaining('Attempt '), findsNWidgets(3));
      expect(find.text(recover ? 'Success' : 'Failed'), findsOneWidget);
      expect(find.text('Late response'), findsNothing);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull);
    });
  }
}
