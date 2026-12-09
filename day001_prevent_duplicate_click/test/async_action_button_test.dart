import 'dart:async';

import 'package:day001_prevent_duplicate_click/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Future<void> Function()? action, {
  void Function(Object, StackTrace)? onError,
}) {
  return MaterialApp(
    home: Scaffold(
      body: AsyncActionButton(
        onPressed: action,
        onError: onError,
        child: const Text('Submit'),
      ),
    ),
  );
}

void main() {
  testWidgets('rapid taps invoke only one action until completion', (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(host(() {
      calls++;
      return gate.future;
    }));

    final button = find.byType(FilledButton);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    await tester.tap(button);
    expect(calls, 1);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('failed action reports error and unlocks', (tester) async {
    final failure = StateError('Request failed');
    Object? reported;
    await tester.pumpWidget(host(
      () async => throw failure,
      onError: (error, _) => reported = error,
    ));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(reported, same(failure));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull);
  });

  testWidgets('completion after disposal does not call setState', (tester) async {
    final gate = Completer<void>();
    await tester.pumpWidget(host(() => gate.future));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('null action disables the button', (tester) async {
    await tester.pumpWidget(host(null));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
  });
}
