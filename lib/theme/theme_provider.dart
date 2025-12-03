import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  // --- CAMBIO AQUÍ: Iniciamos en modo del sistema ---
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    // Si el modo actual es sistema, necesitamos saber cuál es el brillo actual para cambiar al opuesto.
    // Pero para simplificar, el toggle manual forzará un modo específico.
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