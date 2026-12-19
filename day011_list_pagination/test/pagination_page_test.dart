import 'package:day011_list_pagination/main.dart';
import 'package:day011_list_pagination/pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scrolling loads the next page and shows the end state', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(540, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final calls = <int>[];
    await tester.pumpWidget(DemoApp(loader: (page) async {
      calls.add(page);
      return PageResult(
        List.generate(page == 1 ? 12 : 2, (i) => 'Item ${(page - 1) * 12 + i + 1}'),
        hasMore: page == 1,
      );
    }));
    await tester.pumpAndSettle();
    expect(find.text('Loaded: 12 items'), findsOneWidget);
    await tester.drag(find.byKey(const ValueKey('paged-list')), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Loaded: 14 items'), findsOneWidget);
    expect(find.text('Status: done'), findsOneWidget);
    expect(calls, [1, 2]);
  });

  testWidgets('failed page can be retried without clearing existing items', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(540, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var calls = 0;
    await tester.pumpWidget(DemoApp(loader: (page) async {
      calls++;
      if (calls == 2) throw StateError('network');
      return PageResult(
        List.generate(page == 1 ? 12 : 2, (i) => 'Item ${(page - 1) * 12 + i + 1}'),
        hasMore: page == 1,
      );
    }));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const ValueKey('paged-list')), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Loaded: 12 items'), findsOneWidget);
    expect(find.text('Status: error'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry failed page'));
    await tester.tap(find.text('Retry failed page'));
    await tester.pumpAndSettle();
    expect(find.text('Loaded: 14 items'), findsOneWidget);
    expect(find.text('Status: done'), findsOneWidget);
    expect(calls, 3);
  });
}
