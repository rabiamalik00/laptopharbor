import 'package:flutter/material.dart';

/// Soft blue + white + black retail UI (reference: clean shop / lifestyle app).
class AppTheme {
  static const Color _bg = Color(0xFFF0F6FC);
  static const Color _surface = Colors.white;
  static const Color _primary = Color(0xFF0D1B2A);
  static const Color _accent = Color(0xFF5EB7E8);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    primaryColor: _primary,
    scaffoldBackgroundColor: _bg,
    colorScheme: ColorScheme.light(
      primary: _primary,
      secondary: _accent,
      surface: _surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: _primary,
      titleTextStyle: TextStyle(
        color: _primary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: _accent, width: 1.4),
      ),
    ),
    cardTheme: CardThemeData(
      color: _surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
      shadowColor: Colors.transparent,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _primary,
      selectedItemColor: _accent,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
