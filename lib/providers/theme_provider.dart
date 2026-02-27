import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = "app_theme_mode";

  ThemeMode _themeMode = ThemeMode.dark; // Default to Dark for new users

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  // Load saved theme
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);

    if (value == "light") {
      _themeMode = ThemeMode.light;
    } else if (value == "dark") {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.dark; // Default to Dark if not set
    }

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;

    final prefs = await SharedPreferences.getInstance();

    if (mode == ThemeMode.light) {
      await prefs.setString(_key, "light");
    } else if (mode == ThemeMode.dark) {
      await prefs.setString(_key, "dark");
    } else {
      await prefs.setString(_key, "dark");
    }

    notifyListeners();
  }
}
