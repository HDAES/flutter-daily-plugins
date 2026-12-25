import 'package:flutter/material.dart';

/// A single source of truth for the user's theme preference.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController({ThemeMode initialMode = ThemeMode.system})
      : super(initialMode);

  void setMode(ThemeMode mode) => value = mode;
}

/// A shared seed keeps both color schemes consistent.
class AppThemes {
  AppThemes._();

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.light,
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    ),
  );
}
