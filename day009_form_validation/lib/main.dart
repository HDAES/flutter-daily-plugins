import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'validators.dart';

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
    home: const FormPage(),
  );
}

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  String _status = 'Ready';
  int _submissions = 0;

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final valid = _formKey.currentState!.validate();
    setState(() {
      _status = valid ? 'Valid' : 'Invalid';
      if (valid) _submissions++;
    });
  }

  Widget _field(
    String id,
    String label,
    Validator validator, {
    TextInputType? keyboardType,
    bool obscure = false,
  }) => Semantics(
    identifier: '$id-input',
    child: TextFormField(
      key: ValueKey(id),
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: !obscure,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter Tips · Day 009')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Form validation',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Reusable rules · No third-party packages'),
              const SizedBox(height: 24),
              _field('name', 'Name', Validators.requiredText),
              const SizedBox(height: 16),
              _field('email', 'Email', Validators.email,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              _field('phone', 'CN mobile', Validators.mainlandMobile,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              _field('password', 'Password', Validators.password, obscure: true),
              const SizedBox(height: 24),
              Semantics(
                identifier: 'submit-form',
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Validate & submit'),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: 'form-$_status',
                child: Text('Status: $_status',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Semantics(
                identifier: 'submissions-$_submissions',
                child: Text('Accepted submissions: $_submissions'),
              ),
              const SizedBox(height: 12),
              const Text('Local demo only. No data is sent.'),
            ],
          ),
        ),
      ),
    ),
  );
}
