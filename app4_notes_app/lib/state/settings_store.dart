import 'package:material_ui/material_ui.dart';

import '../services/settings_storage.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._storage);

  final SettingsStorage _storage;
  var _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    _themeMode = await _storage.loadTheme();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveTheme(mode);
  }
}
