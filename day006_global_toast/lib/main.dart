import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'global_toast.dart';

final appToast = GlobalToast();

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
    scaffoldMessengerKey: appToast.messengerKey,
    theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
    home: const DemoPage(),
  );
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _count = 0;

  void _notify(String message) {
    if (appToast.show(message, duration: const Duration(seconds: 3))) {
      setState(() => _count++);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter Tips · Day 006')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_outlined, size: 56),
            const SizedBox(height: 20),
            const Text('全局 Toast 消息提示',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('No BuildContext required'),
            const SizedBox(height: 12),
            Semantics(identifier: 'toast-count-$_count',
              child: Text('提示次数 / Messages: $_count')),
            const SizedBox(height: 24),
            Semantics(identifier: 'toast-success',
              child: FilledButton(
                onPressed: () => _notify('Saved successfully'),
                child: const Text('保存成功 / Success'),
              )),
            const SizedBox(height: 12),
            Semantics(identifier: 'toast-error',
              child: FilledButton(
                onPressed: () => _notify('Network error'),
                child: const Text('网络异常 / Error'),
              )),
            const SizedBox(height: 12),
            Semantics(identifier: 'toast-dismiss',
              child: OutlinedButton(
                onPressed: appToast.dismiss,
                child: const Text('关闭提示 / Dismiss'),
              )),
          ],
        ),
      ),
    ),
  );
}
