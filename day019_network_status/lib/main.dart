import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'network_monitor.dart';
import 'network_source.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, this.source});
  final NetworkSource? source;

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> with WidgetsBindingObserver {
  late final NetworkMonitor _monitor;

  @override
  void initState() {
    super.initState();
    _monitor = NetworkMonitor(widget.source ?? createNetworkSource());
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_monitor.refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _monitor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: Scaffold(
          appBar: AppBar(title: const Text('Flutter Tips · Day 019')),
          body: SafeArea(
            child: ValueListenableBuilder<LinkStatus>(
              valueListenable: _monitor,
              builder: (context, status, _) {
                final offline = status == LinkStatus.offline;
                final label = switch (status) {
                  LinkStatus.unknown => 'Checking connection',
                  LinkStatus.offline => 'Offline',
                  LinkStatus.available => 'Network available',
                };
                final colors = Theme.of(context).colorScheme;
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text('Network status',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(offline ? Icons.cloud_off : Icons.cloud_queue,
                                size: 32),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Semantics(
                                identifier: 'status-${status.name}',
                                liveRegion: true,
                                child: Text(label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (offline) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        identifier: 'offline-banner',
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('No network connection. Showing cached content.',
                              style: TextStyle(color: colors.onErrorContainer)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Text('Saved content',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const Card(
                      child: ListTile(
                        title: Text('Flutter daily tips'),
                        subtitle: Text('Example content remains visible offline.'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => unawaited(_monitor.refresh()),
                      child: const Text('Check again'),
                    ),
                    const SizedBox(height: 16),
                    const Text('A network link does not guarantee Internet access. '
                        'Always handle request failures.'),
                  ],
                );
              },
            ),
          ),
        ),
      );
}
