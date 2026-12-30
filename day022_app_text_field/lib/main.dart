import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app_text_field.dart';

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
        home: const InputPage(),
      );
}

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _password = TextEditingController();
  String _status = 'ready';
  int _submissions = 0;

  void _changed(String _) => setState(() => _status = 'ready');

  void _submit() {
    FocusScope.of(context).unfocus();
    final valid = _form.currentState!.validate();
    setState(() {
      _status = valid ? 'valid' : 'invalid';
      if (valid) _submissions++;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 022')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Reusable input field',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text('One component, consistent input behavior.'),
                  const SizedBox(height: 28),
                  AppTextField(
                    key: const Key('name'),
                    identifier: 'name-input',
                    controller: _name,
                    label: 'Display name',
                    hint: 'e.g. Flutter',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter a display name'
                        : null,
                    onChanged: _changed,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('password'),
                    identifier: 'password-input',
                    controller: _password,
                    label: 'Demo password',
                    prefixIcon: Icons.lock_outline,
                    password: true,
                    textInputAction: TextInputAction.done,
                    validator: (value) => (value ?? '').length < 8
                        ? 'Use at least 8 characters'
                        : null,
                    onChanged: _changed,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _name,
                    label: 'Read-only mirror',
                    readOnly: true,
                    clearable: false,
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: 'submit-form',
                    child: FilledButton(
                      onPressed: _submit,
                      child: const Text('Validate form'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    identifier: 'name-length-${_name.text.length}',
                    child: Text('Name length: ${_name.text.length}'),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    identifier: 'form-$_status',
                    liveRegion: true,
                    child: Text('Status: $_status'),
                  ),
                  Semantics(
                    identifier: 'submissions-$_submissions',
                    child: Text('Local validations: $_submissions'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Demo only. No account or network request. '
                      'Use a fictional password.'),
                ],
              ),
            ),
          ),
        ),
      );
}
