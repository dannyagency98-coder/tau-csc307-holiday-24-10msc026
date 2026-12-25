enum Grade {
  a('A', 5),
  b('B', 4),
  c('C', 3),
  d('D', 2),
  e('E', 1),
  f('F', 0);

  const Grade(this.label, this.points);

  final String label;
  final int points;
}

class Course {
  const Course({
    required this.id,
    required this.code,
    required this.units,
    required this.grade,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      units: json['units'] as int,
      grade: Grade.values.byName(json['grade'] as String),
    );
  }

  final String id;
  final String code;
  final int units;
  final Grade grade;

  int get qualityPoints => units * grade.points;

  Map<String, dynamic> toJson() {
    return {'id': id, 'code': code, 'units': units, 'grade': grade.name};
  }
}
