import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'async_action_button.dart';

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
  int _requests = 0;

  Future<void> _submit() async {
    setState(() => _requests++);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('提交成功 / Submitted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 001')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '防止按钮重复点击',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Semantics(
                identifier: 'request-count-$_requests',
                child: Text('请求次数 / Requests: $_requests'),
              ),
              const SizedBox(height: 12),
              const Text('连续点击，观察请求次数与 Loading 状态。'),
              const SizedBox(height: 24),
              SizedBox(
                width: 180,
                child: Semantics(
                  identifier: 'submit-button',
                  child: AsyncActionButton(
                    onPressed: _submit,
                    onError: (error, _) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('提交失败: $error')),
                      );
                    },
                    child: const Text('提交 / Submit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
