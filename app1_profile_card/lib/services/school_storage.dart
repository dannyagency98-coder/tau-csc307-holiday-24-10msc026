import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/attendance.dart';
import '../models/class_session.dart';
import '../models/deadline.dart';

class SchoolStorage {
  static const _timetableKey = 'timetable';
  static const _attendanceKey = 'attendance';
  static const _deadlinesKey = 'deadlines';

  static const keys = [_timetableKey, _attendanceKey, _deadlinesKey];

  Future<List<ClassSession>> loadTimetable() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_timetableKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => ClassSession.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<Map<String, Attendance>> loadAttendance() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_attendanceKey);
    if (source == null) return {};
    try {
      final items = jsonDecode(source) as Map<String, dynamic>;
      return items.map(
        (course, item) =>
            MapEntry(course, Attendance.fromJson(item as Map<String, dynamic>)),
      );
    } on Object {
      return {};
    }
  }

  Future<List<Deadline>> loadDeadlines() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_deadlinesKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => Deadline.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> saveDeadlines(List<Deadline> deadlines) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _deadlinesKey,
      jsonEncode(deadlines.map((deadline) => deadline.toJson()).toList()),
    );
  }

  Future<void> saveTimetable(List<ClassSession> sessions) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _timetableKey,
      jsonEncode(sessions.map((session) => session.toJson()).toList()),
    );
  }

  Future<void> saveAttendance(Map<String, Attendance> attendance) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _attendanceKey,
      jsonEncode(
        attendance.map((course, item) => MapEntry(course, item.toJson())),
      ),
    );
  }
}
