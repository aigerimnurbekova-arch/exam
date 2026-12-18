import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dark / light theme. The saved value is read in the constructor,
/// so main() already knows the theme before runApp().
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._prefs) : _isDark = _prefs.getBool(_key) ?? false;

  static const String _key = 'is_dark_theme';

  final SharedPreferences _prefs;
  bool _isDark;

  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    await _prefs.setBool(_key, value);
  }
}
