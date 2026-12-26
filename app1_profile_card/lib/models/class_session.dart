class ClassSession {
  const ClassSession({
    required this.id,
    required this.course,
    required this.venue,
    required this.weekday,
    required this.start,
    required this.end,
  });

  factory ClassSession.fromJson(Map<String, dynamic> json) {
    return ClassSession(
      id: json['id'] as String,
      course: json['course'] as String,
      venue: json['venue'] as String,
      weekday: json['weekday'] as int,
      start: json['start'] as int,
      end: json['end'] as int,
    );
  }

  final String id;
  final String course;
  final String venue;
  final int weekday;
  final int start;
  final int end;

  bool clashesWith(ClassSession other) {
    return id != other.id &&
        weekday == other.weekday &&
        start < other.end &&
        other.start < end;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course': course,
      'venue': venue,
      'weekday': weekday,
      'start': start,
      'end': end,
    };
  }
}
