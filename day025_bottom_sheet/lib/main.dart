import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'choice_sheet.dart';

void main() {
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

enum SortOrder { newest, oldest, popular }

const choices = [
  SheetChoice(SortOrder.newest, 'Newest first'),
  SheetChoice(SortOrder.oldest, 'Oldest first'),
  SheetChoice(SortOrder.popular, 'Most popular'),
];

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const SortPage(),
      );
}

class SortPage extends StatefulWidget {
  const SortPage({super.key});

  @override
  State<SortPage> createState() => _SortPageState();
}

class _SortPageState extends State<SortPage> {
  SortOrder _selected = SortOrder.newest;
  bool _open = false;
  String _status = 'Ready';

  Future<void> _choose() async {
    if (_open) return;
    setState(() => _open = true);
    final result = await showChoiceSheet<SortOrder>(
      context,
      title: 'Sort articles',
      choices: choices,
      selected: _selected,
    );
    if (!mounted) return;
    setState(() {
      _open = false;
      if (result != null) {
        _selected = result;
        _status = 'Applied';
      } else {
        _status = 'Dismissed';
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 025')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Reusable bottom sheet',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text('Select a sort order and return a typed result.'),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.sort, size: 40),
                      const SizedBox(height: 12),
                      const Text('Current sort order'),
                      Semantics(
                        identifier: 'selected-${_selected.name}',
                        child: Text(choices[_selected.index].label,
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        identifier: 'status-${_status.toLowerCase()}',
                        liveRegion: true,
                        child: Text(_status),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: 'open-sheet',
                child: FilledButton(
                  onPressed: _open ? null : _choose,
                  child: const Text('Choose sort order'),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Try selecting, cancelling, and tapping outside. '
                  'Only an explicit choice changes the selection.'),
            ],
          ),
        ),
      );
}
