import 'package:day021_app_button/app_button.dart';
import 'package:day021_app_button/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

void main() {
  testWidgets('variants use native Material buttons and preserve callbacks',
      (tester) async {
    var clicks = 0;
    await tester.pumpWidget(host(AppButton(
      label: 'Primary',
      onPressed: () => clicks++,
      icon: Icons.check,
    )));
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text('Primary'));
    expect(clicks, 1);
    await tester.pumpWidget(host(AppButton(
      label: 'Secondary',
      variant: AppButtonVariant.secondary,
      onPressed: () => clicks++,
    )));
    expect(find.byType(OutlinedButton), findsOneWidget);
    await tester.tap(find.text('Secondary'));
    expect(clicks, 2);
    await tester.pumpWidget(host(AppButton(
      label: 'Text',
      variant: AppButtonVariant.text,
      onPressed: () => clicks++,
    )));
    expect(find.byType(TextButton), findsOneWidget);
    await tester.tap(find.text('Text'));
    expect(clicks, 3);
  });

  testWidgets('loading and disabled states block taps', (tester) async {
    var clicks = 0;
    await tester.pumpWidget(host(AppButton(
      label: 'Save',
      loading: true,
      loadingLabel: 'Working',
      onPressed: () => clicks++,
    )));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.tap(find.text('Working'));
    expect(clicks, 0);
    await tester.pumpWidget(host(
      const AppButton(label: 'Disabled', onPressed: null),
    ));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.pumpWidget(host(AppButton(
      label: 'Save',
      onPressed: () => clicks++,
    )));
    await tester.tap(find.text('Save'));
    expect(clicks, 1);
  });

  testWidgets('full width and compact layout keep minimum height',
      (tester) async {
    await tester.pumpWidget(host(
      AppButton(label: 'Go', onPressed: () {}),
    ));
    final full = tester.getSize(find.byType(FilledButton));
    expect(full.width, 300);
    expect(full.height, greaterThanOrEqualTo(48));
    await tester.pumpWidget(host(Align(
      alignment: Alignment.centerLeft,
      child: AppButton(label: 'Go', fullWidth: false, onPressed: () {}),
    )));
    final compact = tester.getSize(find.byType(FilledButton));
    expect(compact.width, lessThan(full.width));
    expect(compact.height, greaterThanOrEqualTo(48));
  });

  testWidgets('demo saves and restores button then previews', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    expect(find.text('Saving…'), findsOneWidget);
    expect(find.text('Saving'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Preview clicks: 1'), findsOneWidget);
  });

  testWidgets('removing demo while saving is safe', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1800));
    expect(tester.takeException(), isNull);
  });
}
