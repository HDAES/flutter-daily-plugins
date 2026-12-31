import 'package:day023_skeleton_loading/main.dart';
import 'package:day023_skeleton_loading/skeleton_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({required bool loading, bool reduceMotion = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: SkeletonLoader(
            loading: loading,
            placeholder: const SkeletonBlock(width: 120, height: 20),
            child: const Text('Real content'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('loading replaces real content and shares one animated mask',
      (tester) async {
    await tester.pumpWidget(host(loading: true));
    expect(find.byType(SkeletonBlock), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);
    expect(find.text('Real content'), findsNothing);
    final finder = find.descendant(
      of: find.byType(SkeletonLoader),
      matching: find.byType(AnimatedBuilder),
    );
    final animation = tester.widget<AnimatedBuilder>(finder).listenable
        as Animation<double>;
    await tester.pump();
    final before = animation.value;
    await tester.pump(const Duration(milliseconds: 300));
    expect(animation.value, isNot(before));
    await tester.pumpWidget(host(loading: false));
    await tester.pumpAndSettle();
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.text('Real content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps a static placeholder', (tester) async {
    await tester.pumpWidget(host(loading: true, reduceMotion: true));
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonBlock), findsOneWidget);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.text('Real content'), findsNothing);
    await tester.pumpWidget(host(loading: true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ShaderMask), findsOneWidget);
    await tester.pumpWidget(host(loading: true, reduceMotion: true));
    await tester.pumpAndSettle();
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('demo matches list geometry and can replay loading',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    final cards = find.byType(Card);
    expect(cards, findsNWidgets(3));
    final initial = tester.getRect(cards.first);
    await tester.tap(find.text('Start loading'));
    await tester.pump();
    expect(find.byType(SkeletonBlock), findsNWidgets(9));
    expect(tester.widget<Card>(cards.first).color, Colors.transparent);
    expect(find.text('Reusable components'), findsNothing);
    expect(tester.getRect(cards.first), initial);
    expect(find.byType(ShaderMask), findsOneWidget);
    await tester.tap(find.text('Show content'));
    await tester.pumpAndSettle();
    expect(find.text('Reusable components'), findsOneWidget);
    expect(find.byType(SkeletonBlock), findsNothing);
    expect(tester.getRect(cards.first), initial);
    await tester.tap(find.text('Start loading'));
    await tester.pump();
    expect(find.byType(ShaderMask), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}
