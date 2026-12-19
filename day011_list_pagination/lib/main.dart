import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'pagination.dart';

void main() {
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, this.loader});
  final PageLoader<String>? loader;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
    home: PaginationPage(loader: loader),
  );
}

class PaginationPage extends StatefulWidget {
  const PaginationPage({super.key, this.loader});
  final PageLoader<String>? loader;

  @override
  State<PaginationPage> createState() => _PaginationPageState();
}

class _PaginationPageState extends State<PaginationPage> {
  final _scroll = ScrollController();
  late final PaginationController<String> _paging;
  bool _failedOnce = false;

  Future<PageResult<String>> _mockLoader(int page) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (page == 2 && !_failedOnce) {
      _failedOnce = true;
      throw StateError('Simulated network error');
    }
    final start = (page - 1) * 12;
    final count = (26 - start).clamp(0, 12).toInt();
    return PageResult(
      List.generate(count, (index) => 'Item ${start + index + 1}'),
      hasMore: start + count < 26,
    );
  }

  @override
  void initState() {
    super.initState();
    _paging = PaginationController(widget.loader ?? _mockLoader);
    _scroll.addListener(_onScroll);
    unawaited(_paging.loadNext());
  }

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.hasContentDimensions &&
        _scroll.position.extentAfter < 160 &&
        _paging.error == null) {
      unawaited(_paging.loadNext());
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _paging.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter Tips · Day 011')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _paging,
        builder: (context, _) {
          final items = _paging.items;
          final status = _paging.isLoading
              ? 'loading'
              : _paging.error != null
                  ? 'error'
                  : _paging.hasMore
                      ? 'ready'
                      : 'done';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('List pagination',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    const Text('Scroll near the end to load more'),
                    const SizedBox(height: 10),
                    Semantics(identifier: 'items-${items.length}',
                        child: Text('Loaded: ${items.length} items')),
                    Semantics(identifier: 'status-$status',
                        child: Text('Status: $status')),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  key: const ValueKey('paged-list'),
                  controller: _scroll,
                  itemExtent: 80,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == items.length) return _footer(status);
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(items[index]),
                        subtitle: Text('Page ${index ~/ 12 + 1}'),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _footer(String status) {
    if (status == 'loading') {
      return const Center(child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Text('Loading more...'),
        ],
      ));
    }
    if (status == 'done') {
      return const Center(child: Text('No more items'));
    }
    if (status == 'error') {
      return Center(
        child: Semantics(
          identifier: 'retry-page',
          child: OutlinedButton(
            onPressed: () => unawaited(_paging.loadNext()),
            child: const Text('Retry failed page'),
          ),
        ),
      );
    }
    return Center(
      child: OutlinedButton(
        onPressed: () => unawaited(_paging.loadNext()),
        child: const Text('Load more'),
      ),
    );
  }
}
