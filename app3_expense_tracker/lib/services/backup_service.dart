import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class BackupService {
  const BackupService({required this.app, required this.keys});

  final String app;
  final List<String> keys;

  Future<String> create() async {
    final preferences = await SharedPreferences.getInstance();
    return jsonEncode({
      'app': app,
      'data': {for (final key in keys) key: ?preferences.get(key)},
    });
  }

  Map<String, Object>? read(String source) {
    try {
      final backup = jsonDecode(source.trim()) as Map<String, dynamic>;
      if (backup['app'] != app) return null;
      final data = backup['data'] as Map<String, dynamic>;
      return {
        for (final key in keys)
          if (data[key] case final Object value) key: value,
      };
    } on Object {
      return null;
    }
  }

  Future<void> restore(Map<String, Object> values) async {
    final preferences = await SharedPreferences.getInstance();
    await erase();
    for (final MapEntry(:key, :value) in values.entries) {
      switch (value) {
        case final bool value:
          await preferences.setBool(key, value);
        case final num value:
          await preferences.setDouble(key, value.toDouble());
        case final String value:
          await preferences.setString(key, value);
      }
    }
  }

  Future<void> erase() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in keys) {
      await preferences.remove(key);
    }
  }
}
