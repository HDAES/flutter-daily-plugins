import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app_button.dart';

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
        home: const ButtonPage(),
      );
}

class ButtonPage extends StatefulWidget {
  const ButtonPage({super.key});

  @override
  State<ButtonPage> createState() => _ButtonPageState();
}

class _ButtonPageState extends State<ButtonPage> {
  bool _saving = false;
  bool _saved = false;
  int _secondaryCount = 0;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saved = false;
    });
    // Simulated request, not a real backend.
    try {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
      if (!mounted) return;
      setState(() => _saved = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 021')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Reusable app button',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('One component. Three variants. Consistent states.'),
              const SizedBox(height: 24),
              const Text('PRIMARY / FILLED'),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'save-button',
                child: AppButton(
                  label: 'Save changes',
                  loadingLabel: 'Saving…',
                  icon: Icons.check,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
              const SizedBox(height: 24),
              const Text('SECONDARY / OUTLINED'),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'secondary-button',
                child: AppButton(
                  label: 'Preview',
                  icon: Icons.visibility_outlined,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => setState(() => _secondaryCount++),
                ),
              ),
              const SizedBox(height: 24),
              const Text('TEXT / COMPACT'),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: 'Reset',
                  fullWidth: false,
                  variant: AppButtonVariant.text,
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                            _saved = false;
                            _secondaryCount = 0;
                          }),
                ),
              ),
              const SizedBox(height: 16),
              const AppButton(label: 'Unavailable', onPressed: null),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        identifier: _saving
                            ? 'state-saving'
                            : _saved
                                ? 'state-saved'
                                : 'state-ready',
                        child: Text(
                          _saving ? 'Saving' : _saved ? 'Saved' : 'Ready',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        identifier: 'preview-count-$_secondaryCount',
                        child: Text('Preview clicks: $_secondaryCount'),
                      ),
                      const SizedBox(height: 8),
                      const Text('Simulated save · no network request'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
