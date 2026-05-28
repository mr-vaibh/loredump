import 'package:flutter/material.dart';

class AppTheme {
  static const _black = Color(0xFF0A0A0A);
  static const _offWhite = Color(0xFFF5F0E8);
  static const _accent = Color(0xFFD4A853);
  static const _darkSurface = Color(0xFF1A1A1A);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _black,
        colorScheme: const ColorScheme.dark(
          primary: _accent,
          secondary: _offWhite,
          surface: _darkSurface,
          onPrimary: _black,
          onSecondary: _black,
          onSurface: _offWhite,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _black,
          foregroundColor: _offWhite,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: _offWhite,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: _darkSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: _offWhite, fontSize: 32, fontWeight: FontWeight.w700),
          titleLarge: TextStyle(color: _offWhite, fontSize: 20, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: _offWhite, fontSize: 16, height: 1.6),
          bodyMedium: TextStyle(color: Color(0xFFB0A898), fontSize: 14, height: 1.5),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _darkSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _accent, width: 1.5),
          ),
          hintStyle: const TextStyle(color: Color(0xFF666666)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _accent,
            foregroundColor: _black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8),
          ),
        ),
      );
}
