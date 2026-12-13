import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'countdown_controller.dart';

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
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key, this.seconds = 4, this.now});

  final int seconds;
  final DateTime Function()? now;

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late final CountdownController _cooldown;
  int _sends = 0;

  @override
  void initState() {
    super.initState();
    _cooldown = CountdownController(seconds: widget.seconds, now: widget.now);
  }

  void _send() {
    // Simulates a successful send; no SMS or network request is made.
    if (_cooldown.start()) setState(() => _sends++);
  }

  @override
  void dispose() {
    _cooldown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 005')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AnimatedBuilder(
              animation: _cooldown,
              builder: (context, _) {
                final remaining = _cooldown.remaining;
                final running = _cooldown.isRunning;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, size: 56),
                    const SizedBox(height: 18),
                    const Text(
                      '验证码倒计时',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text('防止重复发送 · Countdown Timer'),
                    const SizedBox(height: 30),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Semantics(
                              identifier: 'send-count-$_sends',
                              child: Text('发送次数 / Sends: $_sends'),
                            ),
                            const SizedBox(height: 16),
                            Semantics(
                              identifier: 'remaining-$remaining',
                              child: Text(
                                '${remaining}s',
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: Semantics(
                                identifier: 'send-button',
                                child: FilledButton(
                                  onPressed: running ? null : _send,
                                  child: Text(running ? '${remaining}s 后重发' : '发送验证码'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      running ? '冷却中 / Please wait' : '可以发送 / Ready',
                      style: TextStyle(
                        color: running ? null : Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '演示冷却 ${widget.seconds} 秒，不发送真实短信。',
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
