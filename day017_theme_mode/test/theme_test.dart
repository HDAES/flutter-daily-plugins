import 'package:day017_theme_mode/main.dart';
import 'package:day017_theme_mode/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to system and notifies only on changes', () {
    final controller = ThemeController();
    addTearDown(controller.dispose);
    var calls = 0;
    controller.addListener(() => calls++);
    expect(controller.value, ThemeMode.system);
    controller.setMode(ThemeMode.dark);
    controller.setMode(ThemeMode.dark);
    expect(controller.value, ThemeMode.dark);
    expect(calls, 1);
    controller.setMode(ThemeMode.light);
    expect(calls, 2);
  });

  test('light and dark schemes have the correct brightness', () {
    expect(AppThemes.light.brightness, Brightness.light);
    expect(AppThemes.dark.brightness, Brightness.dark);
  });

  testWidgets('manual override and system changes resolve correctly',
      (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.text('Actual theme: light'), findsOneWidget);

    await tester.tap(find.text('Use dark'));
    await tester.pumpAndSettle();
    expect(find.text('Actual theme: dark'), findsOneWidget);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use light'));
    await tester.pumpAndSettle();
    expect(find.text('Actual theme: light'), findsOneWidget);

    await tester.tap(find.text('Use system'));
    await tester.pumpAndSettle();
    expect(find.text('Actual theme: dark'), findsOneWidget);
    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(find.text('Actual theme: light'), findsOneWidget);
  });

  testWidgets('global theme reaches a newly pushed route', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.tap(find.text('Use dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();
    expect(find.text('Details theme: dark'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Preference: dark'), findsOneWidget);
  });
}
