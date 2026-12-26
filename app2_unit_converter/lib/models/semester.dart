import '../services/gpa_calculator.dart';
import 'academic_record.dart';
import 'course.dart';

class Semester {
  const Semester({
    required this.name,
    required this.courses,
    required this.result,
    this.before,
  });

  factory Semester.fromJson(Map<String, dynamic> json) {
    return Semester(
      name: json['name'] as String,
      courses: (json['courses'] as List<dynamic>)
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList(),
      result: AcademicRecord.fromJson(json['result'] as Map<String, dynamic>),
      before: switch (json['before']) {
        final Map<String, dynamic> record => AcademicRecord.fromJson(record),
        _ => null,
      },
    );
  }

  final String name;
  final List<Course> courses;
  final AcademicRecord result;
  final AcademicRecord? before;

  double get gpa => GpaCalculator.gpa(courses);

  int get units => GpaCalculator.totalUnits(courses);

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'courses': courses.map((course) => course.toJson()).toList(),
      'result': result.toJson(),
      'before': before?.toJson(),
    };
  }
}
