import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'refresh_controller.dart';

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
  final _indicator = GlobalKey<RefreshIndicatorState>();
  late final RefreshController<String> controller;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    controller = RefreshController<String>(
      loader: _fetch,
      pageSize: 3,
      initialItems: const ['Initial 1', 'Initial 2', 'Initial 3'],
    );
  }

  Future<List<String>> _fetch(int page) async {
    if (page == 1) _revision++;
    final prefix = _revision == 0 ? 'Initial' : 'Fresh $_revision';
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    return List.generate(3, (i) => '$prefix / ${(page - 1) * 3 + i + 1}');
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter Tips · Day 013')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final items = controller.items;
            final status = controller.refreshing
                ? 'refreshing'
                : controller.loadingMore
                    ? 'loading-more'
                    : controller.error != null
                        ? 'error'
                        : 'ready';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Pull to refresh',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Swipe down to reload the first page'),
                const SizedBox(height: 16),
                Semantics(
                  identifier: 'status-$status',
                  child: Text('Status: $status'),
                ),
                Semantics(
                  identifier: 'next-page-${controller.nextPage}',
                  child: Text('Next page: ${controller.nextPage}'),
                ),
                Semantics(
                  identifier: 'items-${items.length}',
                  child: Text('Items: ${items.length}'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Semantics(
                      identifier: 'refresh-button',
                      child: OutlinedButton(
                        onPressed: controller.refreshing
                            ? null
                            : () { _indicator.currentState?.show(); },
                        child: const Text('Refresh'),
                      ),
                    ),
                    Semantics(
                      identifier: 'load-more',
                      child: FilledButton(
                        onPressed: controller.refreshing ||
                                controller.loadingMore || !controller.hasMore
                            ? null : controller.loadMore,
                        child: const Text('Load more'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (controller.error != null)
                  const Text('Request failed. Existing items kept.'),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: RefreshIndicator(
                      key: _indicator,
                      onRefresh: controller.refresh,
                      child: ListView.builder(
                        key: const ValueKey('refresh-list'),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: ClampingScrollPhysics(),
                        ),
                        itemCount: items.isEmpty ? 1 : items.length,
                        itemBuilder: (context, i) {
                          if (items.isEmpty) {
                            return const ListTile(title: Text('No items yet'));
                          }
                          return ListTile(
                            leading: const Icon(Icons.article_outlined),
                            title: Text(items[i]),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Local simulated requests · No network'),
              ],
            );
          },
        ),
      ),
    ),
  );
}
