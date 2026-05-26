import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF455A64);
  static const Color accentColor = Color(0xFF009688);
  static const Color versionUpToDate = Color(0xFF43A047);
  static const Color versionOutdated = Color(0xFFE53935);
  static const Color versionUntracked = Color(0xFFFFB300);

  static const _fontFallback = ['PingFang SC', 'Microsoft YaHei', 'Noto Sans SC', 'sans-serif'];

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: primaryColor,
    brightness: Brightness.light,
    fontFamilyFallback: _fontFallback,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: primaryColor,
    brightness: Brightness.dark,
    fontFamilyFallback: _fontFallback,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static ThemeData oceanTheme = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF00695C),
    brightness: Brightness.light,
    fontFamilyFallback: _fontFallback,
  );

  static ThemeData forestTheme = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF2E7D32),
    brightness: Brightness.light,
    fontFamilyFallback: _fontFallback,
  );

  static ThemeData themeFromName(String name) {
    switch (name) {
      case 'dark':
        return darkTheme;
      case 'ocean':
        return oceanTheme;
      case 'forest':
        return forestTheme;
      default:
        return lightTheme;
    }
  }
}
