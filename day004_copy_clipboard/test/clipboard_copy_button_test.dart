import 'dart:async';

import 'package:day004_copy_clipboard/clipboard_copy_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(String text, {ValueChanged<bool>? onResult}) => MaterialApp(
      home: Scaffold(
        body: ClipboardCopyButton(text: text, onResult: onResult),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final buttonFinder = find.byWidgetPredicate((widget) => widget is FilledButton);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('writes exact text and reports successful copy', (tester) async {
    Object? data;
    bool? result;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') data = call.arguments;
      return null;
    });
    await tester.pumpWidget(host('FLUTTER-004', onResult: (ok) => result = ok));
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(data, {'text': 'FLUTTER-004'});
    expect(result, isTrue);
    expect(find.text('已复制 / Copied'), findsOneWidget);
  });

  testWidgets('platform failure reports failure and permits retry', (tester) async {
    bool? result;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        throw PlatformException(code: 'denied');
      }
      return null;
    });
    await tester.pumpWidget(host('example', onResult: (ok) => result = ok));
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(find.text('复制失败 / Copy failed'), findsOneWidget);
    expect(tester.widget<FilledButton>(buttonFinder).onPressed,
        isNotNull);
  });

  testWidgets('empty text disables copy', (tester) async {
    await tester.pumpWidget(host(''));
    expect(tester.widget<FilledButton>(buttonFinder).onPressed,
        isNull);
  });

  testWidgets('pending write blocks duplicate taps', (tester) async {
    final gate = Completer<Object?>();
    var writes = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) {
      if (call.method == 'Clipboard.setData') {
        writes++;
        return gate.future;
      }
      return Future<Object?>.value(null);
    });
    await tester.pumpWidget(host('example'));
    final button = buttonFinder;
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    expect(writes, 1);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    gate.complete(null);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('completion after disposal does not invoke callback', (tester) async {
    final gate = Completer<Object?>();
    var callbacks = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) {
      if (call.method == 'Clipboard.setData') return gate.future;
      return Future<Object?>.value(null);
    });
    await tester.pumpWidget(host('example', onResult: (_) => callbacks++));
    await tester.tap(buttonFinder);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    gate.complete(null);
    await tester.pumpAndSettle();
    expect(callbacks, 0);
    expect(tester.takeException(), isNull);
  });
}
