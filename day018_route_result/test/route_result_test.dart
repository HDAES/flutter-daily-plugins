import 'package:day018_route_result/delivery_route.dart';
import 'package:day018_route_result/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('typed arguments preserve the original selection', () {
    const args = DeliveryArgs(orderId: 'A-018', current: Delivery.express);
    expect(args.orderId, 'A-018');
    expect(args.current, Delivery.express);
    expect(args.current.label, 'Express');
  });

  testWidgets('passes arguments and applies a confirmed result', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Change delivery'));
    await tester.pumpAndSettle();
    expect(find.text('Order: A-018'), findsOneWidget);
    expect(find.text('Current: Standard'), findsOneWidget);
    await tester.tap(find.text('Select Express'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery: Express'), findsOneWidget);
    expect(find.text('Result: confirmed'), findsOneWidget);
    await tester.tap(find.text('Change delivery'));
    await tester.pumpAndSettle();
    expect(find.text('Current: Express'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery: Express'), findsOneWidget);
    expect(find.text('Result: cancelled'), findsOneWidget);
  });

  testWidgets('back without a result preserves existing data', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Change delivery'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Delivery: Standard'), findsOneWidget);
    expect(find.text('Result: cancelled'), findsOneWidget);
  });

  testWidgets('awaited route completion is safe after owner is removed',
      (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    final show = ValueNotifier<bool>(true);
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigator,
      home: ValueListenableBuilder<bool>(
        valueListenable: show,
        builder: (_, visible, __) =>
            visible ? const OrderPage() : const SizedBox.shrink(),
      ),
    ));
    await tester.tap(find.text('Change delivery'));
    await tester.pumpAndSettle();
    show.value = false;
    await tester.pump();
    navigator.currentState!.pop<Delivery>(Delivery.express);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    show.dispose();
  });
}
