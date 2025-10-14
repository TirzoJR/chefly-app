import 'package:flutter/material.dart';

// Definimos toda tu paleta de colores como constantes para fácil acceso.
class AppColors {
  // Modo Claro
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color foregroundLight = Color(0xFF252628); // oklch(0.145 0 0)
  static const Color orange50 = Color(0xFFFFF7ED);
  static const Color orange500 = Color(0xFFF97316);
  static const Color orange600 = Color(0xFFEA580C);
  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red500 = Color(0xFFEF4444);
  static const Color primary = Color(0xFF030213);
  static const Color primaryForeground = Color(0xFFFFFFFF);
  static const Color destructive = Color(0xFFD4183D);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color inputBackground = Color(0xFFF3F3F5);

  // Modo Oscuro (Ejemplos, se pueden ajustar)
  static const Color backgroundDark = Color(0xFF121212);
  static const Color foregroundDark = Color(0xFFE0E0E0);
  static const Color inputBackgroundDark = Color(0xFF2E2E2E);
}

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: Colors.transparent, // Hacemos transparente para el gradiente
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    colorScheme: const ColorScheme.light(
      primary: AppColors.orange500,
      secondary: AppColors.orange600,
      background: AppColors.backgroundLight,
      surface: AppColors.backgroundLight,
      onPrimary: AppColors.primaryForeground,
      onSecondary: Colors.white,
      onBackground: AppColors.foregroundLight,
      onSurface: AppColors.foregroundLight,
      error: AppColors.destructive,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: AppColors.orange500, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryForeground,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.orange500,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    scaffoldBackgroundColor: Colors.transparent,
    brightness: Brightness.dark,
    primaryColor: AppColors.orange500,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.orange500,
      secondary: AppColors.orange600,
      background: AppColors.backgroundDark,
      surface: AppColors.backgroundDark,
      onPrimary: AppColors.primaryForeground,
      onSecondary: Colors.white,
      onBackground: AppColors.foregroundDark,
      onSurface: AppColors.foregroundDark,
      error: AppColors.destructive,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBackgroundDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: AppColors.orange500, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.orange500,
        foregroundColor: AppColors.primaryForeground,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.orange500,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );
}
