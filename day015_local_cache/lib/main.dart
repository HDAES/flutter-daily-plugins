import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'preferences_store.dart';
import 'ttl_cache.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DemoApp(store: PreferencesStore()));
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, required this.store});

  final CacheStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: CachePage(store: store),
      );
}

class CachePage extends StatefulWidget {
  const CachePage({super.key, required this.store});

  final CacheStore store;

  @override
  State<CachePage> createState() => _CachePageState();
}

class _CachePageState extends State<CachePage> {
  static const _key = 'flutter_tips.day015.sample.v1';
  static const _ttl = Duration(seconds: 60);
  late final TtlCache _cache = TtlCache(widget.store);
  bool _busy = false;
  String _status = 'Ready';
  String _detail = 'Read or save a sample.';

  Future<void> _run(Future<(String, String)> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = 'Working';
    });
    try {
      final (status, detail) = await action();
      if (!mounted) return;
      setState(() {
        _status = status;
        _detail = detail;
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = 'Error';
        _detail = 'Storage unavailable. Try again.';
        _busy = false;
      });
    }
  }

  Future<(String, String)> _read() async {
    final value = await _cache.read(_key);
    return value == null
        ? ('Miss', 'No valid cached data.')
        : ('Hit', value);
  }

  Future<(String, String)> _save() async {
    await _cache.write(_key, 'Flutter sample', _ttl);
    return ('Saved', 'Flutter sample · TTL 60 seconds');
  }

  Future<(String, String)> _simulateExpiry() async {
    if (await _cache.read(_key) == null) {
      return ('Miss', 'Save a valid sample before simulating expiry.');
    }
    // Use a separate clock only for this read, not for persistent writes.
    final futureClock = TtlCache(widget.store,
        now: () => DateTime.now().add(const Duration(seconds: 61)));
    final value = await futureClock.read(_key);
    return value == null
        ? ('Expired', 'Simulated +61s · cache miss')
        : ('Hit', value);
  }

  Future<(String, String)> _clear() async {
    await _cache.clear(_key);
    return ('Cleared', 'Only this sample key removed.');
  }

  Widget _button(String id, String label,
          Future<(String, String)> Function() action) =>
      Semantics(
        identifier: id,
        child: OutlinedButton(
          onPressed: _busy ? null : () => _run(action),
          child: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 015')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Local cache + TTL',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Persistent JSON · expires after 60 seconds'),
              const SizedBox(height: 24),
              _button('save', 'Save sample', _save),
              _button('read', 'Read cache', _read),
              _button('expire', 'Simulate +61s & read', _simulateExpiry),
              _button('clear', 'Clear cache', _clear),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CACHE STATUS'),
                      const SizedBox(height: 8),
                      Semantics(
                        identifier: 'status-$_status',
                        liveRegion: true,
                        child: Text(_status,
                            style: Theme.of(context).textTheme.headlineSmall),
                      ),
                      const SizedBox(height: 12),
                      Text(_detail),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Simulated time affects only that read. '
                  'No sensitive data or network requests.'),
            ],
          ),
        ),
      );
}
