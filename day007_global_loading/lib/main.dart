import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'global_loading.dart';

final appLoading = GlobalLoading();

void main() {
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      builder: (context, child) => LoadingOverlay(
        controller: appLoading,
        child: child!,
      ),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _calls = 0;
  String _status = 'Ready';

  Future<void> _request({required bool fail}) async {
    setState(() {
      _calls++;
      _status = 'Working';
    });
    try {
      await appLoading.run(() async {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (fail) throw StateError('Simulated failure');
      });
      if (mounted) setState(() => _status = 'Success');
    } catch (_) {
      if (mounted) setState(() => _status = 'Failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 007')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Global Loading',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('One overlay for async operations'),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'request-count-$_calls',
                child: Text('Requests: $_calls'),
              ),
              Semantics(
                identifier: 'status-$_status',
                child: Text('Status: $_status'),
              ),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'request-success',
                child: FilledButton(
                  onPressed: () => _request(fail: false),
                  child: const Text('Simulate success'),
                ),
              ),
              Semantics(
                identifier: 'request-error',
                child: OutlinedButton(
                  onPressed: () => _request(fail: true),
                  child: const Text('Simulate failure'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
