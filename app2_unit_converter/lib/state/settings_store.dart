import 'package:material_ui/material_ui.dart';

import '../services/settings_storage.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._storage);

  static const decimalOptions = [2, 4, 6];

  final SettingsStorage _storage;
  var _themeMode = ThemeMode.system;
  var _decimals = 4;

  ThemeMode get themeMode => _themeMode;

  int get decimals => _decimals;

  Future<void> load() async {
    _themeMode = await _storage.loadTheme();
    final decimals = await _storage.loadDecimals();
    if (decimalOptions.contains(decimals)) _decimals = decimals!;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveTheme(mode);
  }

  Future<void> setDecimals(int decimals) async {
    _decimals = decimals;
    notifyListeners();
    await _storage.saveDecimals(decimals);
  }
}
