enum NoteRepeat {
  daily('Every day'),
  weekly('Every week'),
  monthly('Every month');

  const NoteRepeat(this.label);

  final String label;

  static NoteRepeat? fromName(String? name) => values.asNameMap()[name];

  DateTime nextAfter(DateTime dueDate, {required DateTime today}) {
    var steps = 1;
    while (!_shifted(dueDate, steps).isAfter(today)) {
      steps++;
    }
    return _shifted(dueDate, steps);
  }

  DateTime _shifted(DateTime date, int steps) {
    if (this != monthly) {
      final days = this == daily ? 1 : 7;
      return DateTime(date.year, date.month, date.day + days * steps);
    }
    final lastDay = DateTime(date.year, date.month + steps + 1, 0).day;
    return DateTime(
      date.year,
      date.month + steps,
      date.day > lastDay ? lastDay : date.day,
    );
  }
}
