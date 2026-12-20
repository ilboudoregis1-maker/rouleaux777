import 'package:flutter/material.dart';

class C {
  static const night = Color(0xFF0B1330);
  static const nightSoft = Color(0xFF131C42);
  static const gold = Color(0xFFD4AF37);
  static const cream = Color(0xFFF5F0E6);
  static const violet = Color(0xFF4B2E83);
  static const ink = Color(0xFF1B1B2F);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'serif',
      scaffoldBackgroundColor: C.night,
      colorScheme: const ColorScheme.dark(
        primary: C.gold,
        secondary: C.violet,
        surface: C.night,
        onSurface: C.cream,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: C.night,
        foregroundColor: C.gold,
        elevation: 0,
        centerTitle: true,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: C.nightSoft,
        indicatorColor: C.violet,
      ),
    );
