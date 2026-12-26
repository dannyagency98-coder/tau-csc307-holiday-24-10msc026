import 'package:material_ui/material_ui.dart';

import '../models/deadline.dart';

String formatDaysLeft(int days) => switch (days) {
  < -1 => '${-days} days late',
  -1 => '1 day late',
  0 => 'Today',
  1 => 'Tomorrow',
  _ => '$days days left',
};

String formatDeadlineDate(BuildContext context, DateTime date) {
  return MaterialLocalizations.of(context).formatFullDate(date);
}

IconData iconForDeadline(DeadlineKind kind) => switch (kind) {
  DeadlineKind.assignment => Icons.assignment_rounded,
  DeadlineKind.test => Icons.quiz_rounded,
  DeadlineKind.exam => Icons.school_rounded,
  DeadlineKind.project => Icons.construction_rounded,
};
