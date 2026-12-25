import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'theme_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  final _controller = ThemeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: _controller,
        builder: (context, mode, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppThemes.light,
          darkTheme: AppThemes.dark,
          themeMode: mode,
          home: ThemePage(controller: _controller),
        ),
      );
}

class ThemePage extends StatelessWidget {
  const ThemePage({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mode = controller.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 017')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Global theme', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('One preference, every screen.'),
            const SizedBox(height: 24),
            for (final option in ThemeMode.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Semantics(
                  identifier: 'choose-' + option.name,
                  child: OutlinedButton.icon(
                    onPressed: () => controller.setMode(option),
                    icon: Icon(
                      option == mode ? Icons.check_circle : Icons.circle_outlined,
                    ),
                    label: Text('Use ' + option.name),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      identifier: 'mode-' + mode.name,
                      child: Text('Preference: ' + mode.name),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      identifier: 'brightness-' + theme.brightness.name,
                      child: Text(
                        'Actual theme: ' + theme.brightness.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const DetailsPage(),
                        ),
                      ),
                      child: const Text('Open details'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('System follows the device preference. '
                'This demo keeps the selection in memory.'),
          ],
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: Center(
          child: Text('Details theme: ' + Theme.of(context).brightness.name),
        ),
      );
}
