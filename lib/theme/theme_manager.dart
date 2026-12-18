import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NovaColors {
  static const Color darkBackground = Color(0xFF101114);
  static const Color darkSurface = Color(0xFF1A1C22);
  static const Color darkFunctionButton = Color(0xFF282B33);
  static const Color darkTextPrimary = Color(0xFFF5F6F8);
  static const Color darkTextSecondary = Color(0xFF8E929B);

  static const Color lightBackground = Color(0xFFF4F5F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightFunctionButton = Color(0xFFE4E6EC);
  static const Color lightTextPrimary = Color(0xFF14161A);
  static const Color lightTextSecondary = Color(0xFF666B75);

  static const Color accentOrange = Color(0xFFFF9F43);
  static const Color accentOrangeDark = Color(0xFFE8862E);
}

class ThemeManager extends ChangeNotifier {
  static const String _themeKey = 'nova_calculator_theme_mode';

  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeKey);
    if (saved == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeKey,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: NovaColors.darkBackground,
        colorScheme: const ColorScheme.dark(
          primary: NovaColors.accentOrange,
          secondary: NovaColors.accentOrange,
          surface: NovaColors.darkSurface,
          onPrimary: Colors.white,
          onSurface: NovaColors.darkTextPrimary,
        ),
        useMaterial3: true,
      );

  static ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: NovaColors.lightBackground,
        colorScheme: const ColorScheme.light(
          primary: NovaColors.accentOrange,
          secondary: NovaColors.accentOrange,
          surface: NovaColors.lightSurface,
          onPrimary: Colors.white,
          onSurface: NovaColors.lightTextPrimary,
        ),
        useMaterial3: true,
      );
}
