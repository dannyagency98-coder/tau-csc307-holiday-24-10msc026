import '../models/course.dart';

class AcademicRecord {
  const AcademicRecord({required this.cgpa, required this.units});

  final double cgpa;
  final int units;
}

abstract final class GpaCalculator {
  static const maxPoint = 5.0;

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
