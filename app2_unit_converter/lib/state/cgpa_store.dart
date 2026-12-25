import 'package:flutter/foundation.dart';

import '../models/academic_record.dart';
import '../models/course.dart';
import '../models/target_plan.dart';
import '../services/cgpa_storage.dart';
import '../services/gpa_calculator.dart';

class CgpaStore extends ChangeNotifier {
  CgpaStore(this._storage);

  final CgpaStorage _storage;
  final List<Course> _courses = [];
  AcademicRecord? _previous;
  TargetPlan? _target;

  List<Course> get courses => List.unmodifiable(_courses);

  AcademicRecord? get previous => _previous;

  TargetPlan? get target => _target;

  double? get requiredGpa {
    final plan = _target;
    return plan == null
        ? null
        : GpaCalculator.requiredGpa(_courses, _previous, plan);
  }

  double get gpa => GpaCalculator.gpa(_courses);

  double get result {
    final record = _previous;
    return record == null ? gpa : GpaCalculator.cgpa(_courses, record);
  }

  bool get hasResult => _courses.isNotEmpty || _previous != null;

  Future<void> load() async {
    _courses.addAll(await _storage.loadCourses());
    _previous = await _storage.loadRecord();
    _target = await _storage.loadTarget();
    notifyListeners();
  }

  Future<void> save(Course course) {
    final index = _courses.indexWhere((item) => item.id == course.id);
    if (index == -1) {
      _courses.add(course);
    } else {
      _courses[index] = course;
    }
    return _commit();
  }

  Future<void> insert(int index, Course course) {
    _courses.insert(index.clamp(0, _courses.length), course);
    return _commit();
  }

  Future<int> remove(Course course) async {
    final index = _courses.indexWhere((item) => item.id == course.id);
    if (index != -1) {
      _courses.removeAt(index);
      await _commit();
    }
    return index;
  }

  Future<void> setPrevious(AcademicRecord? record) async {
    _previous = record;
    notifyListeners();
    await _storage.saveRecord(record);
  }

  Future<void> finishSemester() {
    return restore(
      const [],
      AcademicRecord(
        cgpa: result,
        units: GpaCalculator.totalUnits(_courses) + (_previous?.units ?? 0),
      ),
    );
  }

  Future<void> restore(List<Course> courses, AcademicRecord? previous) async {
    _courses
      ..clear()
      ..addAll(courses);
    _previous = previous;
    await _commit();
    await _storage.saveRecord(previous);
  }

  Future<void> setTarget(TargetPlan? target) async {
    _target = target;
    notifyListeners();
    await _storage.saveTarget(target);
  }

  Future<void> _commit() async {
    notifyListeners();
    await _storage.saveCourses(_courses);
  }
}
