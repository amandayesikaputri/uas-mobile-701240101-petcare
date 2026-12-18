import 'package:flutter/material.dart';

class AppTheme {
  static const Color peach = Color(0xFFFF8A80);
  static const Color mint = Color(0xFF6EE7B7);
  static const Color butter = Color(0xFFFDE68A);
  static const Color creamBg = Color(0xFFFFFBF5);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF2D2A32);
  static const Color textMuted = Color(0xFF6E6A75);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: peach,
      primary: peach,
      secondary: mint,
      tertiary: butter,
      surface: cardSurface,
      background: creamBg,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: creamBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBg,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFF0E6DC)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE8DDD2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE8DDD2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: peach, width: 2),
        ),
      ),
    );
  }
}