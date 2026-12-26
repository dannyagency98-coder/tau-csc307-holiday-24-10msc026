enum DeadlineKind {
  assignment('Assignment'),
  test('Test'),
  exam('Exam'),
  project('Project');

  const DeadlineKind(this.label);

  final String label;
}

class Deadline {
  const Deadline({
    required this.id,
    required this.title,
    required this.kind,
    required this.date,
    this.isDone = false,
  });

  factory Deadline.fromJson(Map<String, dynamic> json) {
    return Deadline(
      id: json['id'] as String,
      title: json['title'] as String,
      kind: DeadlineKind.values.byName(json['kind'] as String),
      date: DateTime.parse(json['date'] as String),
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final DeadlineKind kind;
  final DateTime date;
  final bool isDone;

  int daysLeft(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(today).inDays;
  }

  Deadline withDone(bool isDone) {
    return Deadline(
      id: id,
      title: title,
      kind: kind,
      date: date,
      isDone: isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'kind': kind.name,
      'date': date.toIso8601String(),
      'isDone': isDone,
    };
  }
}
