import 'package:flutter/material.dart';

class AppTheme {
  static const Color seedColor = Color(0xFF0077B6);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seedColor,
        brightness: Brightness.light,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seedColor,
        brightness: Brightness.dark,
      );
}
