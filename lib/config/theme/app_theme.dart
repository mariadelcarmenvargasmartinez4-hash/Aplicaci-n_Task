import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF000000), // Deep black
      primaryColor: const Color(0xFFA855F7), // Neon purple
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFA855F7),
        secondary: Color(0xFF10B981), // Electric green
        surface: Color(0xFF312E81), // Deep indigo
        error: Color(0xFFEF4444), // Red for alerts/warnings
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        displayMedium: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: Colors.white, fontSize: 14),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 12),
        labelSmall: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 0.5),
      ),
    );
  }
}
