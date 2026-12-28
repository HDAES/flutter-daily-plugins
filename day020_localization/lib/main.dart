import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'locale_controller.dart';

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
  final controller = LocaleController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
        valueListenable: controller,
        builder: (context, locale, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
          locale: locale,
          supportedLocales: LocaleController.supported,
          localizationsDelegates: const [
            AppStrings.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: LanguagePage(controller: controller),
        ),
      );
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key, required this.controller});
  final LocaleController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final preference = controller.value?.languageCode ?? 'system';
    final material = MaterialLocalizations.of(context);

    Widget option(String id, String label, Locale? locale) => Semantics(
          identifier: 'choose-$id',
          child: OutlinedButton(
            onPressed: () => controller.select(locale),
            child: Text(label),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Tips · Day 020')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(strings.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      identifier: 'welcome-$language',
                      child: Text(strings.welcome,
                          style: Theme.of(context).textTheme.headlineSmall),
                    ),
                    const SizedBox(height: 8),
                    Text(strings.description),
                    const SizedBox(height: 12),
                    Semantics(
                      identifier: 'preference-$preference',
                      child: Text('Preference: $preference'),
                    ),
                    Text('Resolved locale: $language'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            option('system', strings.system, null),
            option('en', 'English', const Locale('en')),
            option('es', 'Español', const Locale('es')),
            const SizedBox(height: 24),
            Text(strings.builtIn),
            Text(material.cancelButtonLabel, key: const ValueKey('cancel-label')),
          ],
        ),
      ),
    );
  }
}
