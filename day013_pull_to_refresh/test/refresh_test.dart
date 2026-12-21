import 'dart:async';

import 'package:day013_pull_to_refresh/main.dart';
import 'package:day013_pull_to_refresh/refresh_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('refresh replaces items and resets pagination', () async {
    final pages = <int>[];
    final c = RefreshController<int>(
      loader: (page) async {
        pages.add(page);
        return page == 1 ? [10, 11] : [12, 13];
      },
      pageSize: 2,
      initialItems: [1, 2],
    );
    addTearDown(c.dispose);
    await c.loadMore();
    expect(c.nextPage, 3);
    await c.refresh();
    expect(c.items, [10, 11]);
    expect(c.nextPage, 2);
    await c.loadMore();
    expect(c.items, [10, 11, 12, 13]);
    expect(pages, [2, 1, 2]);
  });

  test('refresh invalidates an older in-flight page', () async {
    final old = Completer<List<int>>();
    final c = RefreshController<int>(
      loader: (page) => page == 1 ? Future.value([10, 11]) : old.future,
      pageSize: 2,
      initialItems: [1, 2],
    );
    addTearDown(c.dispose);
    final pending = c.loadMore();
    await c.refresh();
    old.complete([3, 4]);
    await pending;
    expect(c.items, [10, 11]);
    expect(c.nextPage, 2);
    expect(c.loadingMore, isFalse);
  });

  test('failed refresh preserves items and the next page', () async {
    final c = RefreshController<int>(
      loader: (page) async {
        if (page == 1) throw StateError('offline');
        return [3, 4];
      },
      pageSize: 2,
      initialItems: [1, 2],
    );
    addTearDown(c.dispose);
    await c.loadMore();
    await c.refresh();
    expect(c.items, [1, 2, 3, 4]);
    expect(c.nextPage, 3);
    expect(c.error, isA<StateError>());
    expect(c.refreshing, isFalse);
  });

  test('empty first page stops pagination and duplicate refresh is ignored',
      () async {
    final response = Completer<List<int>>();
    var calls = 0;
    final c = RefreshController<int>(
      loader: (_) { calls++; return response.future; },
      pageSize: 2,
    );
    addTearDown(c.dispose);
    final first = c.refresh();
    await c.refresh();
    await c.loadMore();
    expect(calls, 1);
    response.complete([]);
    await first;
    expect(c.items, isEmpty);
    expect(c.hasMore, isFalse);
    await c.loadMore();
    expect(calls, 1);
  });

  test('late refresh completion after disposal is ignored', () async {
    final response = Completer<List<int>>();
    final c = RefreshController<int>(
      loader: (_) => response.future,
      pageSize: 2,
      initialItems: [1, 2],
    );
    final pending = c.refresh();
    c.dispose();
    response.complete([10, 11]);
    await pending;
    expect(c.items, [1, 2]);
  });

  testWidgets('drag short list to refresh and replace data', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(540, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DemoApp());
    expect(find.text('Initial 1'), findsOneWidget);
    final list = find.byKey(const ValueKey('refresh-list'));
    await tester.drag(list, const Offset(0, 420));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Status: refreshing'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('Fresh 1 / 1'), findsOneWidget);
    expect(find.text('Initial 1'), findsNothing);
    expect(find.text('Next page: 2'), findsOneWidget);
  });

  testWidgets('load more then refresh via desktop button resets page',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Load more'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('Next page: 3'), findsOneWidget);
    expect(find.text('Items: 6'), findsOneWidget);
    await tester.tap(find.text('Refresh'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Status: refreshing'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('Next page: 2'), findsOneWidget);
    expect(find.text('Items: 3'), findsOneWidget);
    expect(find.text('Fresh 1 / 1'), findsOneWidget);
  });
}
