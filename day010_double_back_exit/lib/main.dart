import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'double_back_exit.dart';

void main() {
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, this.gate, this.simulate});
  final DoubleBackExitGate? gate;
  // Override in widget tests only. Never send a native exit on Web.
  final bool? simulate;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
    home: ExitPage(
      gate: gate,
      simulate: kIsWeb ||
          (simulate ?? defaultTargetPlatform != TargetPlatform.android),
    ),
  );
}

class ExitPage extends StatefulWidget {
  const ExitPage({super.key, this.gate, required this.simulate});
  final DoubleBackExitGate? gate;
  final bool simulate;

  @override
  State<ExitPage> createState() => _ExitPageState();
}

class _ExitPageState extends State<ExitPage> {
  late final _gate = widget.gate ?? DoubleBackExitGate();
  Timer? _expiry;
  String _status = 'ready';
  int _requests = 0;

  void _handleBack() {
    _expiry?.cancel();
    final exit = _gate.registerBack();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    setState(() {
      _status = exit ? 'exit-requested' : 'armed';
      if (exit) _requests++;
    });
    if (exit) {
      if (!kIsWeb && !widget.simulate) {
        unawaited(SystemNavigator.pop());
      }
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: const Text('Press back again to exit'),
      duration: _gate.window,
    ));
    _expiry = Timer(_gate.window, () {
      if (!mounted) return;
      _gate.reset();
      setState(() => _status = 'ready');
      messenger.hideCurrentSnackBar();
    });
  }

  @override
  void dispose() {
    _expiry?.cancel();
    _gate.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _handleBack();
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 010')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.exit_to_app, size: 64),
              const SizedBox(height: 20),
              const Text('Double back to exit',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Confirmation window: ${_gate.window.inMilliseconds / 1000}s'),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'back-$_status',
                child: Text(
                  _status == 'armed'
                      ? 'Waiting for second back'
                      : _status == 'exit-requested'
                          ? 'Exit requested'
                          : 'Ready',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Semantics(
                identifier: 'requests-$_requests',
                child: Text('Exit requests: $_requests'),
              ),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'try-back',
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Try back'),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.simulate || kIsWeb
                    ? 'Simulation only. This demo will not close.'
                    : 'Android: use the system back button or gesture.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
