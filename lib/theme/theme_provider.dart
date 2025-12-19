import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  // Iniciamos en modo del sistema
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {

    if (_themeMode == ThemeMode.light) {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }
    notifyListeners();
  }

  // Función opcional para volver al modo automático
  void setSystemMode() {
    _themeMode = ThemeMode.system;
    notifyListeners();
  }
}