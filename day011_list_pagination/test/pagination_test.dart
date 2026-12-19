import 'dart:async';

import 'package:day011_list_pagination/pagination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('overlapping load requests invoke the loader once', () async {
    final pending = Completer<PageResult<int>>();
    var calls = 0;
    final controller = PaginationController<int>((page) {
      calls++;
      expect(page, 1);
      return pending.future;
    });
    addTearDown(controller.dispose);
    final first = controller.loadNext();
    await controller.loadNext();
    expect(calls, 1);
    expect(controller.isLoading, isTrue);
    pending.complete(const PageResult([1, 2], hasMore: true));
    await first;
    expect(controller.items, [1, 2]);
    expect(controller.nextPage, 2);
    expect(controller.isLoading, isFalse);
  });

  test('failed page preserves previous data and retries same page', () async {
    final calls = <int>[];
    var failed = false;
    final controller = PaginationController<int>((page) async {
      calls.add(page);
      if (page == 2 && !failed) {
        failed = true;
        throw StateError('network');
      }
      return PageResult([page], hasMore: page < 2);
    });
    addTearDown(controller.dispose);
    await controller.loadNext();
    await controller.loadNext();
    expect(controller.items, [1]);
    expect(controller.nextPage, 2);
    expect(controller.error, isA<StateError>());
    expect(controller.isLoading, isFalse);
    await controller.loadNext();
    expect(controller.items, [1, 2]);
    expect(controller.error, isNull);
    expect(calls, [1, 2, 2]);
  });

  test('last page stops future requests', () async {
    var calls = 0;
    final controller = PaginationController<int>((page) async {
      calls++;
      return const PageResult([1], hasMore: false);
    });
    addTearDown(controller.dispose);
    await controller.loadNext();
    await controller.loadNext();
    expect(calls, 1);
    expect(controller.hasMore, isFalse);
  });

  test('empty final page is handled', () async {
    final controller = PaginationController<int>(
      (page) async => const PageResult([], hasMore: false),
    );
    addTearDown(controller.dispose);
    await controller.loadNext();
    expect(controller.items, isEmpty);
    expect(controller.hasMore, isFalse);
  });

  test('disposing during a pending request prevents late updates', () async {
    final pending = Completer<PageResult<int>>();
    final controller = PaginationController<int>((page) => pending.future);
    final future = controller.loadNext();
    controller.dispose();
    pending.complete(const PageResult([1], hasMore: false));
    await future;
    expect(controller.items, isEmpty);
  });
}
