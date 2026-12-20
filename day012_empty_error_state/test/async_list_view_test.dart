import 'dart:async';

import 'package:day012_empty_error_state/async_list_view.dart';
import 'package:day012_empty_error_state/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pending snapshots ignore retained data and errors', () {
    expect(
      listStatus(const AsyncSnapshot<List<int>>.withData(
          ConnectionState.waiting, [1])),
      ListStatus.loading,
    );
    expect(
      listStatus(AsyncSnapshot<List<int>>.withError(
          ConnectionState.waiting, StateError('old'))),
      ListStatus.loading,
    );
  });

  test('completed snapshots distinguish empty, error and data', () {
    expect(listStatus(const AsyncSnapshot<List<int>>.withData(
        ConnectionState.done, [])), ListStatus.empty);
    expect(listStatus(const AsyncSnapshot<List<int>>.withData(
        ConnectionState.done, [1])), ListStatus.data);
    expect(listStatus(AsyncSnapshot<List<int>>.withError(
        ConnectionState.done, StateError('failed'))), ListStatus.error);
  });

  testWidgets('demo shows loading then empty', (tester) async {
    await tester.pumpWidget(const DemoApp());
    expect(find.text('Loading...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.text('No items yet'), findsOneWidget);
  });

  testWidgets('failed request can retry and show real list data',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fail'));
    await tester.pump();
    expect(find.text('Loading...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load items'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Loading...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Widgets'), findsOneWidget);
    expect(find.text('Unable to load items'), findsNothing);
  });

  testWidgets('replaced Future ignores stale completion', (tester) async {
    final old = Completer<List<String>>();
    final current = Completer<List<String>>();
    Widget view(Future<List<String>> future) => MaterialApp(
          home: Scaffold(
            body: AsyncListView<String>(
              future: future,
              onRetry: () {},
              itemBuilder: (context, item) => Text(item),
            ),
          ),
        );
    await tester.pumpWidget(view(old.future));
    await tester.pumpWidget(view(current.future));
    current.complete(['New result']);
    await tester.pumpAndSettle();
    old.complete(['Old result']);
    await tester.pumpAndSettle();
    expect(find.text('New result'), findsOneWidget);
    expect(find.text('Old result'), findsNothing);
  });
}
