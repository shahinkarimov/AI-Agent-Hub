import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkBg = Color(0xFF0C1017);
  static const Color panelBg = Color(0xFF161E29);
  static const Color gold = Color(0xFFFBBF24);
  static const Color jade = Color(0xFF10B981);
  static const Color ruby = Color(0xFFE63946);
  static const Color sapphire = Color(0xFF2A6FDB);
  static const Color amethyst = Color(0xFF9333EA);
  static const Color cyan = Color(0xFF06B6D4);

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      fontFamily: 'Segoe UI',
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: jade,
        surface: panelBg,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: const Color(0xFF1F2937),
          elevation: 6,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFFDE68A), width: 1.5),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
