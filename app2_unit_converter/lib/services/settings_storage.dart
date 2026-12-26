import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const _themeKey = 'themeMode';
  static const _decimalsKey = 'decimalPlaces';

  Future<ThemeMode> loadTheme() async {
    final preferences = await SharedPreferences.getInstance();
    final name = preferences.getString(_themeKey);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> saveTheme(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, mode.name);
  }

  Future<int?> loadDecimals() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_decimalsKey);
  }

  Future<void> saveDecimals(int decimals) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_decimalsKey, decimals);
  }
}
