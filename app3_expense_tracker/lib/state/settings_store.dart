import 'package:material_ui/material_ui.dart';

import '../services/settings_storage.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._storage);

  final SettingsStorage _storage;
  var _themeMode = ThemeMode.system;
  var _hidesAmounts = false;

  ThemeMode get themeMode => _themeMode;

  bool get hidesAmounts => _hidesAmounts;

  Future<void> load() async {
    _themeMode = await _storage.loadTheme();
    _hidesAmounts = await _storage.loadHidesAmounts();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveTheme(mode);
  }

  Future<void> toggleHidesAmounts() async {
    _hidesAmounts = !_hidesAmounts;
    notifyListeners();
    await _storage.saveHidesAmounts(_hidesAmounts);
  }
}
