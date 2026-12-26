import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/attendance.dart';
import '../state/school_store.dart';
import '../widgets/attendance_card.dart';
import '../widgets/empty_message.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key, required this.store});

  final SchoolStore store;

  void _update(
    BuildContext context,
    String course,
    Attendance attendance,
    String message,
  ) {
    HapticFeedback.selectionClick();
    final previous = store.attendanceFor(course);
    store.setAttendance(course, attendance);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('$course $message'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.setAttendance(course, previous),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final courses = store.courses;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  if (courses.isEmpty)
                    const EmptyMessage(
                      title: 'No courses yet',
                      detail:
                          'Add classes to your timetable, then mark each one '
                          'present or missed here.',
                    ),
                  for (final course in courses)
                    _buildCourse(context, course, store.attendanceFor(course)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCourse(
    BuildContext context,
    String course,
    Attendance attendance,
  ) {
    return AttendanceCard(
      key: ValueKey(course),
      course: course,
      attendance: attendance,
      onRecorded: (isPresent) => _update(
        context,
        course,
        attendance.record(isPresent: isPresent),
        isPresent ? 'marked present' : 'marked missed',
      ),
      onCleared: () =>
          _update(context, course, const Attendance(), 'attendance cleared'),
    );
  }
}
