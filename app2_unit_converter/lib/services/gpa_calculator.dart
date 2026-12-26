import 'dart:math' as math;

import '../models/academic_record.dart';
import '../models/course.dart';
import '../models/target_plan.dart';
import '../utils/count_text.dart';

abstract final class GpaCalculator {
  static const maxPoint = 5.0;
  static const classBoundaries = [1.0, 1.5, 2.4, 3.5, 4.5];
  static const degreeClasses = [
    (name: 'First Class', minimum: 4.5),
    (name: 'Second Class Upper', minimum: 3.5),
    (name: 'Second Class Lower', minimum: 2.4),
    (name: 'Third Class', minimum: 1.5),
    (name: 'Pass', minimum: 1.0),
  ];

  static int totalUnits(List<Course> courses) {
    return courses.fold(0, (total, course) => total + course.units);
  }

  static int totalPoints(List<Course> courses) {
    return courses.fold(0, (total, course) => total + course.qualityPoints);
  }

  static double gpa(List<Course> courses) {
    final units = totalUnits(courses);
    return units == 0 ? 0 : totalPoints(courses) / units;
  }

  static double cgpa(List<Course> courses, AcademicRecord previous) {
    final units = totalUnits(courses) + previous.units;
    if (units == 0) return 0;
    final points = totalPoints(courses) + previous.cgpa * previous.units;
    return points / units;
  }

  static String summary(
    List<Course> courses, {
    required double result,
    required AcademicRecord? previous,
  }) {
    return [
      '${previous == null ? 'GPA' : 'CGPA'}: ${result.toStringAsFixed(2)}, '
          '${classOfDegree(result)}',
      for (final course in courses)
        '${course.code}: ${course.grade.label}, ${countText(course.units, 'unit')}',
    ].join('\n');
  }

  static double requiredGpa(
    List<Course> courses,
    AcademicRecord? previous,
    TargetPlan plan,
  ) {
    final earnedUnits = totalUnits(courses) + (previous?.units ?? 0);
    final earnedPoints =
        totalPoints(courses) + (previous?.cgpa ?? 0) * (previous?.units ?? 0);
    final targetPoints = plan.cgpa * (earnedUnits + plan.unitsLeft);
    return (targetPoints - earnedPoints) / plan.unitsLeft;
  }

  static double roundUp(double value) {
    return math.max(0, ((value * 100) - 1e-6).ceil() / 100);
  }

  static String classOfDegree(double value) {
    final rounded = (value * 100).round() / 100;
    for (final (:name, :minimum) in degreeClasses) {
      if (rounded >= minimum) return name;
    }
    return 'Fail';
  }
}
