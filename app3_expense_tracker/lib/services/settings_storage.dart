import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const _themeKey = 'themeMode';
  static const _hiddenKey = 'hideAmounts';

  Future<ThemeMode> loadTheme() async {
    final preferences = await SharedPreferences.getInstance();
    final name = preferences.getString(_themeKey);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> saveTheme(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, mode.name);
  }

  Future<bool> loadHidesAmounts() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_hiddenKey) ?? false;
  }

  Future<void> saveHidesAmounts(bool hidesAmounts) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_hiddenKey, hidesAmounts);
  }
}
