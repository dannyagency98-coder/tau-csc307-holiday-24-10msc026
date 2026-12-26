import '../models/unit_category.dart';
import 'gpa_calculator.dart';

abstract final class Validators {
  static const maxCourseUnits = 12;
  static const maxScore = 100;
  static const maxTotalUnits = 400;
  static const maxMeasurement = 1e15;

  static double? parseNumber(String? input) {
    final value = double.tryParse((input ?? '').trim().replaceAll(',', ''));
    return value != null && value.isFinite ? value : null;
  }

  static String? measurement(
    String? input,
    UnitCategory category,
    MeasurementUnit unit,
  ) {
    if (input == null || input.trim().isEmpty) return 'Enter a value';
    final value = parseNumber(input);
    if (value == null) return 'Enter a valid number';
    if (value.abs() > maxMeasurement) return 'That number is too large';
    if (unit.toBase(value) < category.minimumBase - 1e-9) {
      return category == UnitCategory.temperature
          ? 'That is below absolute zero'
          : '${category.label} cannot be negative';
    }
    return null;
  }

  static String? courseCode(String? input) {
    return input == null || input.trim().isEmpty ? 'Enter a course' : null;
  }

  static String? courseUnits(String? input) {
    if (input == null || input.trim().isEmpty) return 'Enter units';
    final units = int.tryParse(input.trim());
    if (units == null) return 'Whole number only';
    if (units < 1 || units > maxCourseUnits) return 'Use 1 to $maxCourseUnits';
    return null;
  }

  static String? score(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final score = int.tryParse(input.trim());
    if (score == null) return 'Whole number only';
    if (score < 0 || score > maxScore) return 'Use 0 to $maxScore';
    return null;
  }

  static String? semesterName(String? input) {
    return input == null || input.trim().isEmpty ? 'Enter a name' : null;
  }

  static String? previousCgpa(String? input) {
    if (input == null || input.trim().isEmpty) return 'Enter your CGPA';
    final value = parseNumber(input);
    if (value == null) return 'Enter a valid number';
    if (value < 0 || value > GpaCalculator.maxPoint) return 'Use 0 to 5';
    return null;
  }

  static String? previousUnits(String? input) {
    if (input == null || input.trim().isEmpty) return 'Enter total units';
    final units = int.tryParse(input.trim());
    if (units == null) return 'Whole number only';
    if (units < 1 || units > maxTotalUnits) return 'Use 1 to $maxTotalUnits';
    return null;
  }
}
