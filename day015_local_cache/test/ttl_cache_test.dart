import 'package:day015_local_cache/main.dart';
import 'package:day015_local_cache/ttl_cache.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements CacheStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

void main() {
  late MemoryStore store;
  late TtlCache cache;
  late DateTime now;
  setUp(() {
    store = MemoryStore();
    now = DateTime.utc(2026, 1, 1);
    cache = TtlCache(store, now: () => now);
  });

  test('missing key returns null', () async {
    expect(await cache.read('missing'), isNull);
  });

  test('fresh entry survives a new cache instance', () async {
    await cache.write('a', 'data', const Duration(seconds: 10));
    now = now.add(const Duration(seconds: 9));
    expect(await TtlCache(store, now: () => now).read('a'), 'data');
  });

  test('expiry boundary is exclusive and read does not delete', () async {
    await cache.write('a', 'data', const Duration(seconds: 10));
    now = now.add(const Duration(seconds: 10));
    expect(await cache.read('a'), isNull);
    expect(store.values.containsKey('a'), isTrue);
  });

  test('corrupt or incompatible JSON is a miss', () async {
    for (final raw in ['{', '[]', '{"value":1,"expiresAt":9}']) {
      await store.write('a', raw);
      expect(await cache.read('a'), isNull);
    }
  });

  test('invalid TTL does not write', () async {
    await expectLater(cache.write('a', 'data', Duration.zero),
        throwsArgumentError);
    expect(store.values, isEmpty);
  });

  test('clear removes only the requested key', () async {
    await cache.write('a', 'one', const Duration(minutes: 1));
    await cache.write('b', 'two', const Duration(minutes: 1));
    await cache.clear('a');
    expect(await cache.read('a'), isNull);
    expect(await cache.read('b'), 'two');
  });

  testWidgets('demo saves, reads, simulates expiry and clears', (tester) async {
    await tester.pumpWidget(DemoApp(store: store));
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Read cache');
    expect(find.text('Miss'), findsOneWidget);
    await tap('Save sample');
    expect(find.text('Saved'), findsOneWidget);
    await tap('Read cache');
    expect(find.text('Hit'), findsOneWidget);
    expect(find.text('Flutter sample'), findsOneWidget);
    await tap('Simulate +61s & read');
    expect(find.text('Expired'), findsOneWidget);
    await tap('Read cache');
    expect(find.text('Hit'), findsOneWidget);
    await tap('Clear cache');
    expect(find.text('Cleared'), findsOneWidget);
    await tap('Read cache');
    expect(find.text('Miss'), findsOneWidget);
  });
}
