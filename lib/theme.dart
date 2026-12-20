import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class C {
  static const night = Color(0xFF0B1330);
  static const nightSoft = Color(0xFF131C42);
  static const gold = Color(0xFFD4AF37);
  static const goldDeep = Color(0xFF9A7618);
  static const cream = Color(0xFFF5F0E6);
  static const paper = Color(0xFFFBF8F1);
  static const sepia = Color(0xFFF1E4C8);
  static const violet = Color(0xFF4B2E83);
  static const ink = Color(0xFF14172B);
}

extension Pal on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? C.night : C.paper;
  Color get card => isDark ? C.nightSoft : Colors.white;
  Color get fg => isDark ? C.cream : C.ink;
  Color get muted => isDark ? Colors.white60 : Colors.black54;
  Color get accent => isDark ? C.gold : C.goldDeep;
  Color get border => isDark ? Colors.white12 : Colors.black12;
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? C.night : C.paper;
  final fg = dark ? C.cream : C.ink;
  final accent = dark ? C.gold : C.goldDeep;
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    fontFamily: 'serif',
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme(
      brightness: b,
      primary: accent,
      onPrimary: dark ? C.night : Colors.white,
      secondary: C.violet,
      onSecondary: Colors.white,
      error: Colors.redAccent,
      onError: Colors.white,
      surface: bg,
      onSurface: fg,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: accent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle:
          dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? C.nightSoft : Colors.white,
      indicatorColor: dark ? C.violet : C.gold.withAlpha(70),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? C.nightSoft : Colors.white,
    ),
  );
}
