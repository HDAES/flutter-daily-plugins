import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'skeleton_loader.dart';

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
        home: const ArticlesPage(),
      );
}

class ArticlesPage extends StatefulWidget {
  const ArticlesPage({super.key});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  bool _loading = false;
  static const _articles = [
    ('Reusable components', 'Build once, use everywhere'),
    ('Reliable network requests', 'Handle timeouts and retries'),
    ('Local caching', 'Keep content available offline'),
  ];

  Widget _rows({required bool skeleton}) => Column(
        children: [
          for (final article in _articles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                height: 88,
                child: Card(
                  margin: EdgeInsets.zero,
                  // Only the placeholder shapes should be opaque in the mask.
                  color: skeleton ? Colors.transparent : null,
                  surfaceTintColor: skeleton ? Colors.transparent : null,
                  shadowColor: skeleton ? Colors.transparent : null,
                  elevation: skeleton ? 0 : null,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        if (skeleton)
                          const SkeletonBlock(width: 48, height: 48, radius: 12)
                        else
                          const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(Icons.article_outlined, size: 32),
                          ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (skeleton) ...[
                                const SkeletonBlock(width: 170, height: 18),
                                const SizedBox(height: 10),
                                const SkeletonBlock(width: 120, height: 12),
                              ] else ...[
                                Text(article.$1,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text(article.$2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 023')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Skeleton loading',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Reserve the layout while data is loading.'),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'start-loading',
                child: FilledButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() => _loading = true),
                  child: const Text('Start loading'),
                ),
              ),
              Semantics(
                identifier: 'finish-loading',
                child: OutlinedButton(
                  onPressed: !_loading
                      ? null
                      : () => setState(() => _loading = false),
                  child: const Text('Show content'),
                ),
              ),
              const SizedBox(height: 16),
              if (_loading)
                Semantics(
                  key: const ValueKey('loading'),
                  identifier: 'state-loading',
                  child: const Text('Loading articles…'),
                )
              else
                Semantics(
                  key: const ValueKey('ready'),
                  identifier: 'state-ready',
                  child: const Text('Articles ready'),
                ),
              const SizedBox(height: 12),
              SkeletonLoader(
                loading: _loading,
                loadingLabel: 'Loading articles',
                placeholder: _rows(skeleton: true),
                child: Semantics(
                  identifier: 'article-content',
                  container: true,
                  child: _rows(skeleton: false),
                ),
              ),
              const Text('Manual demo: start loading, then show content. '
                  'No network request is made.'),
            ],
          ),
        ),
      );
}
