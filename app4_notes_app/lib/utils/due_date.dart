import 'package:intl/intl.dart';

enum DueStatus { overdue, today, upcoming }

DateTime dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

DueStatus dueStatus(DateTime dueDate, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  if (dueDate.isBefore(today)) return DueStatus.overdue;
  return dueDate == today ? DueStatus.today : DueStatus.upcoming;
}

String formatDueBadge(DateTime dueDate, {required bool isDone, DateTime? now}) {
  if (isDone) return 'Due ${DateFormat('d MMM').format(dueDate)}';
  return dueStatus(dueDate, now: now) == DueStatus.overdue
      ? 'Overdue'
      : formatDueDate(dueDate, now: now);
}

String formatDueDate(DateTime dueDate, {DateTime? now}) {
  final current = now ?? DateTime.now();
  if (dueDate == DateTime(current.year, current.month, current.day + 1)) {
    return 'Due tomorrow';
  }
  final isFarAway = dueDate.difference(current).inDays.abs() > 300;
  final year = isFarAway ? ' ${dueDate.year}' : '';
  return switch (dueStatus(dueDate, now: current)) {
    DueStatus.overdue => 'Overdue, ${DateFormat('d MMM').format(dueDate)}$year',
    DueStatus.today => 'Due today',
    DueStatus.upcoming => 'Due ${DateFormat('EEE d MMM').format(dueDate)}$year',
  };
}
