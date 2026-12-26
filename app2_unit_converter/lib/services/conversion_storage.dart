import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_conversion.dart';

class ConversionStorage {
  static const _savedKey = 'savedConversions';

  static const keys = [_savedKey];

  Future<List<SavedConversion>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_savedKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => SavedConversion.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(List<SavedConversion> conversions) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _savedKey,
      jsonEncode(conversions.map((item) => item.toJson()).toList()),
    );
  }
}
