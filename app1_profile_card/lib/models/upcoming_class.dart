import 'class_session.dart';

class UpcomingClass {
  const UpcomingClass._(this.session, this.daysAway, this.isOngoing);

  final ClassSession session;
  final int daysAway;
  final bool isOngoing;

  static UpcomingClass? find(List<ClassSession> sessions, DateTime now) {
    final minute = now.hour * 60 + now.minute;
    UpcomingClass? next;
    for (final session in sessions) {
      var daysAway = (session.weekday - now.weekday) % 7;
      if (daysAway == 0 && session.end <= minute) daysAway = 7;
      final isSooner =
          next == null ||
          daysAway < next.daysAway ||
          (daysAway == next.daysAway && session.start < next.session.start);
      if (isSooner) {
        final isOngoing = daysAway == 0 && session.start <= minute;
        next = UpcomingClass._(session, daysAway, isOngoing);
      }
    }
    return next;
  }
}
