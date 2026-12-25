import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student.dart';

class ProfileStorage {
  static const _studentKey = 'student';
  static const _darkModeKey = 'darkMode';

  Future<Student?> loadStudent() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_studentKey);
    if (source == null) return null;
    try {
      return Student.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<bool> loadDarkMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveStudent(Student student) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_studentKey, jsonEncode(student.toJson()));
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, isDarkMode);
  }
}
