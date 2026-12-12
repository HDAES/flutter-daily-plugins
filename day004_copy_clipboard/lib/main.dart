import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'clipboard_copy_button.dart';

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
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  static const sample = 'FLUTTER-004';
  String _status = 'ready';

  @override
  Widget build(BuildContext context) {
    final copied = _status == 'copied';
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 004')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.content_copy_rounded, size: 52),
                const SizedBox(height: 20),
                const Text('一键复制文本',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('系统剪贴板 · Clipboard API'),
                const SizedBox(height: 30),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('示例邀请码 / Invite code'),
                        const SizedBox(height: 12),
                        const SelectableText(sample,
                            style: TextStyle(fontSize: 24, letterSpacing: 2,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        Semantics(
                          identifier: 'copy-button',
                          child: ClipboardCopyButton(
                            text: sample,
                            onResult: (ok) {
                              if (mounted) {
                                setState(() => _status = ok ? 'copied' : 'failed');
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  identifier: 'copy-status-$_status',
                  child: Text(
                    copied ? '已写入系统剪贴板 / Copied'
                      : _status == 'failed' ? '复制失败，请重试' : '等待复制 / Ready',
                    style: TextStyle(
                      color: copied ? Colors.green.shade700 : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('点击按钮，成功后才显示复制提示。',
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
