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
  const Course({required this.code, required this.units, required this.grade});

  final String code;
  final int units;
  final Grade grade;

  int get qualityPoints => units * grade.points;
}
