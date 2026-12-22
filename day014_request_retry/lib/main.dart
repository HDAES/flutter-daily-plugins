import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'request_with_retry.dart';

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
        home: const RetryDemo(),
      );
}

class RetryDemo extends StatefulWidget {
  const RetryDemo({super.key});

  @override
  State<RetryDemo> createState() => _RetryDemoState();
}

class _RetryDemoState extends State<RetryDemo> {
  final _events = <String>[];
  String _status = 'Ready';
  bool _busy = false;

  void _update(String status, String event, {bool done = false}) {
    if (!mounted) return;
    setState(() {
      _status = status;
      _events.add(event);
      _busy = !done;
    });
  }

  Future<void> _run(bool recover) async {
    if (_busy) return;
    _events.clear();
    var calls = 0;
    try {
      final result = await requestWithRetry<String>(
        () {
          if (!mounted) throw const _Stopped();
          calls++;
          _update('Requesting', 'Attempt $calls of 3');
          final fast = recover && calls == 3;
          return Future<String>.delayed(
            Duration(milliseconds: fast ? 250 : 950),
            () => fast ? 'Received data' : 'Late response',
          );
        },
        timeout: const Duration(milliseconds: 700),
        onRetry: (delay) => _update(
          'Waiting',
          'Timed out · retry in ${delay.inMilliseconds} ms',
        ),
      );
      _update('Success', result, done: true);
    } on TimeoutException {
      _update('Failed', 'Timed out · retry limit reached', done: true);
    } on _Stopped {
      // The page was disposed during a retry delay.
      return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 014')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Timeout & retry',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('700 ms per attempt · 2 retries max'),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'recover',
                child: FilledButton(
                  onPressed: _busy ? null : () => _run(true),
                  child: const Text('Succeed on attempt 3'),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'exhaust',
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _run(false),
                  child: const Text('Always time out'),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        identifier: 'status-$_status',
                        liveRegion: true,
                        child: Text(_status,
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      if (_busy) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                      for (final event in _events)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            identifier: 'event-$event',
                            child: Text(event),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Simulated requests · No network traffic'),
            ],
          ),
        ),
      );
}

class _Stopped implements Exception {
  const _Stopped();
}
