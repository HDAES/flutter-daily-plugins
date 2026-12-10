import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'dismiss_keyboard.dart';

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
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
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
  final _focus = FocusNode();
  String _text = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 002')),
      body: DismissKeyboard(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '点击空白区域收起键盘',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Tap outside to dismiss the keyboard'),
                const SizedBox(height: 28),
                Semantics(
                  identifier: 'demo-input',
                  child: TextField(
                    focusNode: _focus,
                    onChanged: (value) => setState(() => _text = value),
                    decoration: const InputDecoration(
                      labelText: '输入内容 / Input',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  identifier: focused ? 'focus-active' : 'focus-inactive',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: focused
                          ? const Color(0xFFE1EFFF)
                          : const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        focused ? '● 输入框已聚焦 / Focused' : '○ 已失去焦点 / Unfocused',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  identifier: _text.isEmpty ? 'text-empty' : 'text-present',
                  child: Text('保留内容 / Text: $_text', maxLines: 2),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Semantics(
                    container: true,
                    identifier: 'blank-area',
                    label: 'Blank area',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFDCE2EA)),
                      ),
                      child: const Center(
                        child: Text(
                          '点击此处空白区域\nTap the blank area',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.blueGrey),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
