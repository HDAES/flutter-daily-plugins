import 'dart:async';
import 'dart:ui';

import 'package:day008_global_error/global_error.dart';
import 'package:day008_global_error/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('framework handler forwards original exception and stack', () {
    final previous = FlutterError.onError;
    final dispatcher = PlatformDispatcher.instance;
    final previousAsync = dispatcher.onError;
    try {
      final error = StateError('framework');
      final stack = StackTrace.current;
      Object? received;
      StackTrace? receivedStack;
      String? source;
      installGlobalErrorHandlers((e, s, origin) {
        received = e;
        receivedStack = s;
        source = origin;
      });
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      expect(received, same(error));
      expect(receivedStack, same(stack));
      expect(source, 'Flutter');
    } finally {
      FlutterError.onError = previous;
      dispatcher.onError = previousAsync;
    }
  });

  test('async handler returns true and forwards error and stack', () {
    final previous = FlutterError.onError;
    final dispatcher = PlatformDispatcher.instance;
    final previousAsync = dispatcher.onError;
    try {
      final error = StateError('async');
      final stack = StackTrace.current;
      final reports = <Object>[];
      installGlobalErrorHandlers((e, s, origin) {
        reports.addAll([e, s, origin]);
      });
      expect(dispatcher.onError!(error, stack), isTrue);
      expect(reports, [error, stack, 'Async']);
    } finally {
      FlutterError.onError = previous;
      dispatcher.onError = previousAsync;
    }
  });

  test('missing framework stack falls back to an empty stack', () {
    final previous = FlutterError.onError;
    final dispatcher = PlatformDispatcher.instance;
    final previousAsync = dispatcher.onError;
    try {
      StackTrace? received;
      installGlobalErrorHandlers((e, s, origin) => received = s);
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('missing stack')),
      );
      expect(received, StackTrace.empty);
    } finally {
      FlutterError.onError = previous;
      dispatcher.onError = previousAsync;
    }
  });

  test('guarded zone reports a genuinely unhandled Future error', () async {
    final error = StateError('unhandled future');
    final reported = Completer<(Object, StackTrace, String)>();
    runWithErrorZone((e, s, origin) {
      reported.complete((e, s, origin));
    }, () {
      unawaited(Future<void>(() => throw error));
    });
    final (received, stack, source) = await reported.future.timeout(
      const Duration(seconds: 5),
    );
    expect(received, same(error));
    expect(stack.toString(), isNotEmpty);
    expect(source, 'Async');
  });

  testWidgets('report updates count and source in demo', (tester) async {
    final log = ErrorLog();
    await tester.pumpWidget(DemoApp(log: log));
    expect(find.text('Reported: 0'), findsOneWidget);
    log.report(StateError('demo'), StackTrace.empty, 'Flutter');
    await tester.pump();
    expect(find.text('Reported: 1'), findsOneWidget);
    expect(find.text('Source: Flutter'), findsOneWidget);
    log.report(StateError('demo'), StackTrace.empty, 'Async');
    await tester.pump();
    expect(find.text('Reported: 2'), findsOneWidget);
    expect(find.text('Source: Async'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    log.dispose();
  });
}
