import 'package:day020_localization/locale_controller.dart';
import 'package:day020_localization/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('valid selection and duplicate suppression', () {
    final controller = LocaleController();
    addTearDown(controller.dispose);
    var count = 0;
    controller.addListener(() => count++);
    expect(controller.value, isNull);
    controller.select(const Locale('es'));
    controller.select(const Locale('es'));
    expect(controller.value, const Locale('es'));
    controller.select(null);
    expect(controller.value, isNull);
    expect(count, 2);
    expect(() => controller.select(const Locale('fr')), throwsArgumentError);
    expect(controller.value, isNull);
  });

  testWidgets('explicit locale updates app and Material strings', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(dispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    final label = find.byKey(const ValueKey('cancel-label'));
    final english = tester.widget<Text>(label).data;
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Preference: es'), findsOneWidget);
    expect(tester.widget<Text>(label).data, isNot(english));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    expect(tester.widget<Text>(label).data, english);
  });

  testWidgets('system locale changes and explicit override', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.localesTestValue = const [Locale('es', 'ES')];
    addTearDown(dispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    await tester.tap(find.text('Follow system'));
    await tester.pumpAndSettle();
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    dispatcher.localesTestValue = const [Locale('en', 'US')];
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    dispatcher.localesTestValue = const [Locale('fr', 'FR')];
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('Preference: system'), findsOneWidget);
  });
}
