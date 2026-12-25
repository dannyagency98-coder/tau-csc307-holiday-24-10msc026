import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/academic_record.dart';
import '../models/course.dart';

class CgpaStorage {
  static const _coursesKey = 'courses';
  static const _recordKey = 'previousRecord';

  Future<List<Course>> loadCourses() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_coursesKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<AcademicRecord?> loadRecord() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_recordKey);
    if (source == null) return null;
    try {
      return AcademicRecord.fromJson(
        jsonDecode(source) as Map<String, dynamic>,
      );
    } on Object {
      return null;
    }
  }

  Future<void> saveCourses(List<Course> courses) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _coursesKey,
      jsonEncode(courses.map((course) => course.toJson()).toList()),
    );
  }

  Future<void> saveRecord(AcademicRecord? record) async {
    final preferences = await SharedPreferences.getInstance();
    if (record == null) {
      await preferences.remove(_recordKey);
    } else {
      await preferences.setString(_recordKey, jsonEncode(record.toJson()));
    }
  }
}
