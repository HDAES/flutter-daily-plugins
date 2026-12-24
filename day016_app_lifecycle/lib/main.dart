import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'lifecycle_monitor.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        home: const LifecyclePage(),
      );
}

class LifecyclePage extends StatefulWidget {
  const LifecyclePage({super.key});

  @override
  State<LifecyclePage> createState() => _LifecyclePageState();
}

class _LifecyclePageState extends State<LifecyclePage> {
  late final LifecycleMonitor _monitor;

  @override
  void initState() {
    super.initState();
    _monitor = LifecycleMonitor();
  }

  @override
  void dispose() {
    _monitor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 016')),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _monitor,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('App lifecycle',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text('Switch tabs or leave the app, then return.'),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CURRENT STATE'),
                        const SizedBox(height: 8),
                        Semantics(
                          identifier: 'state-${_monitor.state.name}',
                          child: Text(_monitor.state.name,
                              style: Theme.of(context).textTheme.headlineSmall),
                        ),
                        const SizedBox(height: 12),
                        Text(_monitor.isActive
                            ? 'Foreground work enabled'
                            : 'Foreground work suspended'),
                        Semantics(
                          identifier: 'resume-${_monitor.resumeCount}',
                          child: Text('Returns to active: ${_monitor.resumeCount}'),
                        ),
                        Semantics(
                          identifier: 'events-${_monitor.eventCount}',
                          child: Text('State changes: ${_monitor.eventCount}'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Recent lifecycle events',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                for (var i = 0; i < _monitor.history.length; i++)
                  Semantics(
                    identifier: 'history-$i-${_monitor.history[i].name}',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text('${i + 1}. ${_monitor.history[i].name}'),
                    ),
                  ),
                const SizedBox(height: 16),
                const Text('Real lifecycle notifications · no simulated buttons. '
                    'Native-only states depend on the platform.'),
              ],
            ),
          ),
        ),
      );
}
