import 'package:material_ui/material_ui.dart';

import '../models/class_session.dart';
import '../models/upcoming_class.dart';

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

TimeOfDay timeFromMinutes(int minutes) {
  return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

int minutesFromTime(TimeOfDay time) => time.hour * 60 + time.minute;

String formatMinutes(BuildContext context, int minutes) {
  return timeFromMinutes(minutes).format(context);
}

String formatClassHours(BuildContext context, ClassSession session) {
  return '${formatMinutes(context, session.start)} to '
      '${formatMinutes(context, session.end)}';
}

String formatUpcoming(BuildContext context, UpcomingClass upcoming) {
  final session = upcoming.session;
  if (upcoming.isOngoing) {
    return 'Now, until ${formatMinutes(context, session.end)}';
  }
  final day = switch (upcoming.daysAway) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => weekdayNames[session.weekday - 1],
  };
  return '$day at ${formatMinutes(context, session.start)}';
}
