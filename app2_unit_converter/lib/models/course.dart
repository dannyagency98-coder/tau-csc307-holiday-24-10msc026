enum Grade {
  a('A', 5, minimumScore: 70),
  b('B', 4, minimumScore: 60),
  c('C', 3, minimumScore: 50),
  d('D', 2, minimumScore: 45),
  e('E', 1, minimumScore: 40),
  f('F', 0, minimumScore: 0);

  const Grade(this.label, this.points, {required this.minimumScore});

  factory Grade.fromScore(int score) {
    return values.firstWhere(
      (grade) => score >= grade.minimumScore,
      orElse: () => Grade.f,
    );
  }

  final String label;
  final int points;
  final int minimumScore;
}

class Course {
  const Course({
    required this.id,
    required this.code,
    required this.units,
    required this.grade,
    this.score,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      units: json['units'] as int,
      grade: Grade.values.byName(json['grade'] as String),
      score: json['score'] as int?,
    );
  }

  final String id;
  final String code;
  final int units;
  final Grade grade;
  final int? score;

  int get qualityPoints => units * grade.points;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'units': units,
      'grade': grade.name,
      'score': score,
    };
  }
}
