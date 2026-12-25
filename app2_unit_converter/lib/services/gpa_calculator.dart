import 'dart:math' as math;

import '../models/academic_record.dart';
import '../models/course.dart';
import '../models/target_plan.dart';

abstract final class GpaCalculator {
  static const maxPoint = 5.0;
  static const classBoundaries = [1.0, 1.5, 2.4, 3.5, 4.5];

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
    if (rounded >= 4.5) return 'First Class';
    if (rounded >= 3.5) return 'Second Class Upper';
    if (rounded >= 2.4) return 'Second Class Lower';
    if (rounded >= 1.5) return 'Third Class';
    if (rounded >= 1) return 'Pass';
    return 'Fail';
  }
}
