import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'confirm_dialog.dart';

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
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const DialogDemoPage(),
      );
}

class DialogDemoPage extends StatefulWidget {
  const DialogDemoPage({super.key});

  @override
  State<DialogDemoPage> createState() => _DialogDemoPageState();
}

class _DialogDemoPageState extends State<DialogDemoPage> {
  int _deleted = 0;
  bool _dialogOpen = false;
  String _status = 'Ready';
  String _stateId = 'state-ready';

  Future<void> _requestDelete() async {
    if (_dialogOpen) return;
    setState(() => _dialogOpen = true);
    final result = await showConfirmDialog(
      context,
      title: 'Delete draft?',
      message: 'Only explicit confirmation will delete the draft.',
      confirmText: 'Delete',
      destructive: true,
      barrierDismissible: true,
    );
    if (!mounted) return;
    setState(() {
      _dialogOpen = false;
      if (result == true) {
        _deleted++;
        _status = 'Confirmed';
        _stateId = 'state-confirmed';
      } else if (result == false) {
        _status = 'Cancelled';
        _stateId = 'state-cancelled';
      } else {
        _status = 'Dismissed';
        _stateId = 'state-dismissed';
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 024')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Reusable confirm dialog',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text('One reusable dialog. Three distinct outcomes.'),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.description_outlined, size: 40),
                      const SizedBox(height: 12),
                      const Text('Example draft'),
                      const SizedBox(height: 16),
                      Semantics(
                        identifier: _stateId,
                        liveRegion: true,
                        child: Text(_status,
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        identifier: 'deleted-count-$_deleted',
                        child: Text('Deleted items: $_deleted'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: 'open-dialog',
                child: FilledButton(
                  onPressed: _dialogOpen ? null : _requestDelete,
                  child: const Text('Delete draft'),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Try Cancel, tap outside, then confirm. '
                  'This is a simulated deletion; no files are changed.'),
            ],
          ),
        ),
      );
}
