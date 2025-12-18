import 'package:flutter/material.dart';

class AppColors {
  // Modo Claro
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color foregroundLight = Color(0xFF1F2937);
  static const Color orange50 = Color(0xFFFFF7ED);
  static const Color orange500 = Color(0xFFF97316);
  static const Color red50 = Color(0xFFFEF2F2);
  static const Color primary = Color(0xFF111827);
  static const Color primaryForeground = Color(0xFFFFFFFF);
  static const Color destructive = Color(0xFFEF4444);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color inputBackgroundLight = Color(0xFFF3F4F6);

  // Modo Oscuro
  static const Color backgroundDark1 = Color(0xFF0F172A); // <--- AZUL OSCURO PROFUNDO
  static const Color surfaceDark2 = Color(0xFF1E293B);    // Azul un poco más claro para tarjetas
  static const Color foregroundDark3 = Color(0xFFE2E8F0); // Texto blanco hueso
  static const Color backgroundDark = Color(0xFF1E293B);
  static const Color surfaceDark = Color(0xFF334155);
  static const Color foregroundDark = Color(0xFFE2E8F0);
  static const Color inputBackgroundDark = Color(0xFF475569);

  // Degradado del AppBar
  static const Color appBarStartColor = Color(0xFFF97316);
  static const Color appBarEndColor = Color(0xFFEF4444);
}

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    // --- CORRECCIÓN AQUÍ: USA 'CardThemeData' ---
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    colorScheme: const ColorScheme.light(
      primary: AppColors.orange500,
      background: AppColors.backgroundLight,
      surface: AppColors.surfaceLight,
      onPrimary: AppColors.primaryForeground,
      onBackground: AppColors.foregroundLight,
      error: AppColors.destructive,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBackgroundLight,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide.none),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.orange500,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.foregroundDark,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      elevation: 1,
      color: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    colorScheme: const ColorScheme.dark(
      primary: AppColors.orange500,
      background: AppColors.backgroundDark,
      surface: AppColors.surfaceDark,
      onPrimary: AppColors.primaryForeground,
      onBackground: AppColors.foregroundDark,
      error: AppColors.destructive,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBackgroundDark,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide.none),
      hintStyle: TextStyle(color: AppColors.foregroundDark.withOpacity(0.5)),
    ),
  );
}