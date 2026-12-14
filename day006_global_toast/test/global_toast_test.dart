import 'package:day006_global_toast/global_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(GlobalToast toast) => MaterialApp(
  scaffoldMessengerKey: toast.messengerKey,
  home: const Scaffold(body: Text('Home')),
);

void main() {
  test('returns false before mount', () {
    expect(GlobalToast().show('Hello'), isFalse);
  });

  testWidgets('shows floating snackbar without a context', (tester) async {
    final toast = GlobalToast();
    await tester.pumpWidget(host(toast));
    expect(toast.show('Saved'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.widget<SnackBar>(find.byType(SnackBar)).behavior,
        SnackBarBehavior.floating);
    toast.dismiss();
    await tester.pumpAndSettle();
  });

  testWidgets('blank text does not interrupt existing message', (tester) async {
    final toast = GlobalToast();
    await tester.pumpWidget(host(toast));
    toast.show('Saved');
    await tester.pumpAndSettle();
    expect(toast.show('  '), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
  });

  testWidgets('latest message replaces previous message', (tester) async {
    final toast = GlobalToast();
    await tester.pumpWidget(host(toast));
    toast.show('First');
    await tester.pumpAndSettle();
    toast.show('Second');
    toast.show('Third');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsNothing);
    expect(find.text('Third'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('dismiss removes visible message', (tester) async {
    final toast = GlobalToast();
    await tester.pumpWidget(host(toast));
    toast.show('Hello');
    await tester.pumpAndSettle();
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsNothing);
  });

  testWidgets('same messenger can show on a new route', (tester) async {
    final toast = GlobalToast();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigator,
      scaffoldMessengerKey: toast.messengerKey,
      home: const Scaffold(body: Text('Home')),
    ));
    navigator.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Next page')),
    ));
    await tester.pumpAndSettle();
    expect(toast.show('New route'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('New route'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
  });
}
