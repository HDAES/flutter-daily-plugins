import 'package:day010_double_back_exit/double_back_exit.dart';
import 'package:day010_double_back_exit/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real Navigator maybePop attempts follow the two-back rule',
      (tester) async {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    await tester.pumpWidget(DemoApp(gate: gate, simulate: true));
    await tester.tap(find.text('Try back'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting for second back'), findsOneWidget);
    expect(find.text('Exit requests: 0'), findsOneWidget);
    elapsed = const Duration(milliseconds: 500);
    await tester.tap(find.text('Try back'));
    await tester.pumpAndSettle();
    expect(find.text('Exit requested'), findsOneWidget);
    expect(find.text('Exit requests: 1'), findsOneWidget);
    expect(find.text('Double back to exit'), findsOneWidget);
  });

  testWidgets('expired confirmation returns to ready and blocks next back',
      (tester) async {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    await tester.pumpWidget(DemoApp(gate: gate, simulate: true));
    await tester.tap(find.text('Try back'));
    await tester.pumpAndSettle();
    elapsed = const Duration(seconds: 3);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    await tester.tap(find.text('Try back'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting for second back'), findsOneWidget);
    expect(find.text('Exit requests: 0'), findsOneWidget);
    await tester.pumpWidget(const DemoApp(simulate: true));
    // Let any remaining confirmation timer expire.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('confirmed native back sends one mocked SystemNavigator.pop',
      (tester) async {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var exits = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits++;
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(DemoApp(gate: gate, simulate: false));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exits, 0);
    elapsed = const Duration(milliseconds: 500);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exits, 1);
    expect(find.text('Exit requests: 1'), findsOneWidget);
  });
}
