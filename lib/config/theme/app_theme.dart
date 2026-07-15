import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF000000), // Negro puro ideal para pantallas AMOLED de smartwatches
      primaryColor: const Color(0xFF9C27B0), // Púrpura principal
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF9C27B0),
        secondary: Color(0xFF00C853), // Verde
        surface: Color(0xFF1E2738),
      ),
      fontFamily: 'Roboto', // Fuente estándar y limpia
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontSize: 14),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}
