import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'debouncer.dart';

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
      home: const SearchPage(),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _debouncer = Debouncer(
    delay: const Duration(milliseconds: 800),
  );
  int _changes = 0;
  int _requests = 0;
  String _query = '';
  String _lastSearch = '';
  bool _waiting = false;

  void _onChanged(String value) {
    final query = value.trim();
    setState(() {
      _changes++;
      _query = query;
      _waiting = query.isNotEmpty;
      if (query.isEmpty) _lastSearch = '';
    });
    if (query.isEmpty) {
      _debouncer.cancel();
      return;
    }
    _debouncer.run(() {
      if (!mounted) return;
      // Simulated API dispatch: replace with an actual repository call.
      setState(() {
        _requests++;
        _lastSearch = query;
        _waiting = false;
      });
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 003')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '搜索输入框防抖',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Debounce · 停止输入 800ms 后搜索'),
              const SizedBox(height: 28),
              Semantics(
                identifier: 'search-input',
                child: TextField(
                  onChanged: _onChanged,
                  decoration: const InputDecoration(
                    labelText: '搜索 / Search',
                    hintText: 'Flutter',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      identifier: 'changes-$_changes',
                      title: '输入次数',
                      value: _changes,
                      color: const Color(0xFFE9EDF5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Metric(
                      identifier: 'requests-$_requests',
                      title: '模拟请求次数',
                      value: _requests,
                      color: const Color(0xFFD8E9FF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: _waiting ? 'search-waiting' : 'search-idle',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _waiting
                        ? const Color(0xFFFFF1D7)
                        : const Color(0xFFE6F4EA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _waiting ? '等待停止输入…' : '当前无待执行搜索',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('当前输入 / Input: $_query'),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'last-search-$_lastSearch',
                child: Text('最后搜索 / Query: $_lastSearch'),
              ),
              const SizedBox(height: 24),
              const Text(
                '演示只统计模拟 API 调用，不发送网络请求。',
                style: TextStyle(color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.identifier,
    required this.title,
    required this.value,
    required this.color,
  });

  final String identifier;
  final String title;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      identifier: identifier,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: 8),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
