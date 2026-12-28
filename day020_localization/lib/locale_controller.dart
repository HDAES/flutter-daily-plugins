import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// null follows the platform locale; explicit choices override it.
class LocaleController extends ValueNotifier<Locale?> {
  LocaleController() : super(null);

  static const supported = [Locale('en'), Locale('es')];

  void select(Locale? locale) {
    if (locale != null && !supported.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    value = locale;
  }
}

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;
  bool get _spanish => locale.languageCode == 'es';

  String get title => _spanish ? 'Idioma de la aplicación' : 'App language';
  String get welcome => _spanish ? '¡Bienvenido!' : 'Welcome!';
  String get description => _spanish
      ? 'Cambia el idioma sin reiniciar la aplicación.'
      : 'Change the language without restarting the app.';
  String get system => _spanish ? 'Usar idioma del sistema' : 'Follow system';
  String get builtIn => _spanish ? 'Texto del sistema' : 'Built-in label';

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  static const delegate = _AppStringsDelegate();
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      LocaleController.supported.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
