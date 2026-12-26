import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();
  static const steel = Color(0xFF252347);
  static const ink = Color(0xFF242337);
  static const muted = Color(0xFF606076);
  static const line = Color(0xFFE3E3F0);
  static const indigo = Color(0xFF5149B5);
  static const signal = Color(0xFFC1BDFF);

  static ThemeData get industrial {
    final colors = ColorScheme.fromSeed(seedColor: indigo).copyWith(
      primary: indigo,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: line,
      primaryContainer: const Color(0xFFEBEAFF),
      onPrimaryContainer: indigo,
      surfaceTint: Colors.transparent,
    );
    const button = StadiumBorder();
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Color(0xFF9393A9)),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    return base.copyWith(
      focusColor: const Color(0x335149B5),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: indigo,
        selectionColor: Color(0x335149B5),
        selectionHandleColor: indigo,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      scaffoldBackgroundColor: const Color(0xFFF6F6FC),
      dividerTheme: const DividerThemeData(space: 1, thickness: 1, color: line),
      textTheme: base.textTheme.copyWith(
        headlineSmall: const TextStyle(
          fontSize: 26,
          height: 1.16,
          fontWeight: FontWeight.w600,
          letterSpacing: -.6,
          color: ink,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -.3,
          color: ink,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyMedium: const TextStyle(fontSize: 14, height: 1.45, color: muted),
        labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: steel,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        titleTextStyle: TextStyle(
          color: ink,
          fontWeight: FontWeight.w600,
          fontSize: 20,
          letterSpacing: -.4,
        ),
        shape: Border(bottom: BorderSide(color: line)),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: line),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: muted,
        textColor: ink,
        minLeadingWidth: 24,
        contentPadding: EdgeInsets.symmetric(horizontal: 20),
        horizontalTitleGap: 12,
        selectedColor: indigo,
        selectedTileColor: Color(0xFFEFEEFF),
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        subtitleTextStyle: TextStyle(fontSize: 14, height: 1.5, color: muted),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        labelStyle: TextStyle(color: muted),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: indigo, width: 2),
        ),
        errorMaxLines: 3,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: indigo,
          foregroundColor: Colors.white,
          minimumSize: const Size(120, 52),
          shape: button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: button,
          foregroundColor: indigo,
          side: const BorderSide(color: indigo, width: 1.5),
          minimumSize: const Size(120, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: button,
          minimumSize: const Size(64, 48),
        ),
      ),
    );
  }
}
