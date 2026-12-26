import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/academic_record.dart';
import '../models/course.dart';
import '../models/semester.dart';
import '../models/target_plan.dart';

class CgpaStorage {
  static const _coursesKey = 'courses';
  static const _recordKey = 'previousRecord';
  static const _targetKey = 'targetPlan';
  static const _semestersKey = 'semesters';

  static const keys = [_coursesKey, _recordKey, _targetKey, _semestersKey];

  Future<List<Course>> loadCourses() => _loadList(_coursesKey, Course.fromJson);

  Future<List<Semester>> loadSemesters() {
    return _loadList(_semestersKey, Semester.fromJson);
  }

  Future<void> saveSemesters(List<Semester> semesters) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _semestersKey,
      jsonEncode(semesters.map((semester) => semester.toJson()).toList()),
    );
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

  Future<TargetPlan?> loadTarget() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_targetKey);
    if (source == null) return null;
    try {
      return TargetPlan.fromJson(jsonDecode(source) as Map<String, dynamic>);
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

  Future<void> saveTarget(TargetPlan? target) async {
    final preferences = await SharedPreferences.getInstance();
    if (target == null) {
      await preferences.remove(_targetKey);
    } else {
      await preferences.setString(_targetKey, jsonEncode(target.toJson()));
    }
  }

  Future<void> saveRecord(AcademicRecord? record) async {
    final preferences = await SharedPreferences.getInstance();
    if (record == null) {
      await preferences.remove(_recordKey);
    } else {
      await preferences.setString(_recordKey, jsonEncode(record.toJson()));
    }
  }

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(key);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }
}
