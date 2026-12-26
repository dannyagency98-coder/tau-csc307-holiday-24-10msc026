import 'package:flutter/foundation.dart';

import '../models/attendance.dart';
import '../models/class_session.dart';
import '../models/deadline.dart';
import '../models/upcoming_class.dart';
import '../services/school_storage.dart';

class SchoolStore extends ChangeNotifier {
  SchoolStore(this._storage);

  final SchoolStorage _storage;
  final List<ClassSession> _sessions = [];
  final Map<String, Attendance> _attendance = {};
  final List<Deadline> _deadlines = [];

  List<Deadline> get openDeadlines {
    return _deadlines.where((deadline) => !deadline.isDone).toList();
  }

  List<Deadline> get finishedDeadlines {
    return _deadlines.where((deadline) => deadline.isDone).toList();
  }

  List<ClassSession> get sessions => List.unmodifiable(_sessions);

  List<String> get courses {
    return {
      for (final session in _sessions) session.course,
      ..._attendance.keys,
    }.toList()..sort();
  }

  List<ClassSession> sessionsOn(int weekday) {
    return _sessions.where((session) => session.weekday == weekday).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  UpcomingClass? nextClass(DateTime now) => UpcomingClass.find(_sessions, now);

  Attendance attendanceFor(String course) {
    return _attendance[course] ?? const Attendance();
  }

  Future<void> load() async {
    final sessions = await _storage.loadTimetable();
    final attendance = await _storage.loadAttendance();
    final deadlines = await _storage.loadDeadlines();
    _sessions
      ..clear()
      ..addAll(sessions);
    _attendance
      ..clear()
      ..addAll(attendance);
    _deadlines
      ..clear()
      ..addAll(deadlines);
    _sortDeadlines();
    notifyListeners();
  }

  Future<void> saveSession(ClassSession session) async {
    _sessions
      ..removeWhere((item) => item.id == session.id)
      ..add(session);
    notifyListeners();
    await _storage.saveTimetable(_sessions);
  }

  Future<void> removeSession(ClassSession session) async {
    _sessions.removeWhere((item) => item.id == session.id);
    notifyListeners();
    await _storage.saveTimetable(_sessions);
  }

  Future<void> setAttendance(String course, Attendance attendance) async {
    if (attendance.total == 0) {
      _attendance.remove(course);
    } else {
      _attendance[course] = attendance;
    }
    notifyListeners();
    await _storage.saveAttendance(_attendance);
  }

  Future<void> saveDeadline(Deadline deadline) async {
    _deadlines
      ..removeWhere((item) => item.id == deadline.id)
      ..add(deadline);
    _sortDeadlines();
    notifyListeners();
    await _storage.saveDeadlines(_deadlines);
  }

  Future<void> removeDeadline(Deadline deadline) async {
    _deadlines.removeWhere((item) => item.id == deadline.id);
    notifyListeners();
    await _storage.saveDeadlines(_deadlines);
  }

  void _sortDeadlines() => _deadlines.sort((a, b) => a.date.compareTo(b.date));
}
