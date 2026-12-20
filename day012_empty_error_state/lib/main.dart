import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'async_list_view.dart';

void main() {
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
        home: const DemoPage(),
      );
}

enum DemoResult { empty, error, data }

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch(DemoResult.empty);
  }

  Future<List<String>> _fetch(DemoResult result) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (result == DemoResult.error) {
      throw StateError('Simulated request failed');
    }
    if (result == DemoResult.empty) return [];
    return ['Flutter', 'Dart', 'Widgets'];
  }

  void _load(DemoResult result) {
    final next = _fetch(result);
    setState(() {
      _future = next;
    });
  }

  Widget _button(DemoResult result, String text) => Semantics(
        identifier: 'load-${result.name}',
        child: OutlinedButton(
          onPressed: () => _load(result),
          child: Text(text),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 012')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Async list states',
                    style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Loading · Empty · Error · Data'),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _button(DemoResult.empty, 'Empty'),
                    _button(DemoResult.error, 'Fail'),
                    _button(DemoResult.data, 'Load data'),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: AsyncListView<String>(
                        future: _future,
                        onRetry: () => _load(DemoResult.data),
                        itemBuilder: (context, item) => Semantics(
                          identifier: 'item-$item',
                          child: ListTile(
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(item),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Local demo · No network requests'),
              ],
            ),
          ),
        ),
      );
}
