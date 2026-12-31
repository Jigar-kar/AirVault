import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get industrial {
    const steel = Color(0xFF263238);
    const safetyOrange = Color(0xFFFF6F00);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: safetyOrange,
        primary: safetyOrange,
        onPrimary: Colors.white,
        surface: const Color(0xFFF2F4F5),
        onSurface: const Color(0xFF1C2529),
      ),
      scaffoldBackgroundColor: const Color(0xFFE7EAEC),
      appBarTheme: const AppBarTheme(
        backgroundColor: steel,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: safetyOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size(120, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }
}
