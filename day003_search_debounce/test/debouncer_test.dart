import 'package:day003_search_debounce/debouncer.dart';
import 'package:day003_search_debounce/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only the last action runs after the full quiet interval',
      (tester) async {
    final debounce = Debouncer();
    final calls = <String>[];
    debounce.run(() => calls.add('f'));
    await tester.pump(const Duration(milliseconds: 200));
    debounce.run(() => calls.add('fl'));
    await tester.pump(const Duration(milliseconds: 200));
    debounce.run(() => calls.add('flutter'));
    await tester.pump(const Duration(milliseconds: 499));
    expect(calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(calls, ['flutter']);
    debounce.dispose();
  });

  testWidgets('cancel discards the pending callback', (tester) async {
    final debounce = Debouncer();
    var calls = 0;
    debounce.run(() => calls++);
    debounce.cancel();
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 0);
    debounce.run(() => calls++);
    await tester.pump(const Duration(milliseconds: 500));
    expect(calls, 1);
    debounce.dispose();
  });

  testWidgets('dispose cancels and rejects future work', (tester) async {
    final debounce = Debouncer();
    var calls = 0;
    debounce.run(() => calls++);
    debounce.dispose();
    debounce.run(() => calls++);
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 0);
  });

  testWidgets('search UI dispatches only the latest query', (tester) async {
    await tester.pumpWidget(const DemoApp());
    final input = find.byType(TextField);
    await tester.enterText(input, 'f');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(input, 'flu');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(input, 'flutter');
    await tester.pump(const Duration(milliseconds: 799));
    expect(find.text('最后搜索 / Query: '), findsOneWidget);
    expect(find.text('等待停止输入…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('最后搜索 / Query: flutter'), findsOneWidget);
    expect(find.text('当前无待执行搜索'), findsOneWidget);
  });

  testWidgets('clearing input cancels an outstanding search', (tester) async {
    await tester.pumpWidget(const DemoApp());
    final input = find.byType(TextField);
    await tester.enterText(input, 'flutter');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(input, '');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('最后搜索 / Query: '), findsOneWidget);
    expect(find.text('当前无待执行搜索'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('leaving the page cancels pending search', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
