import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import '../widgets/adaptive_tab_layout.dart';
import '../widgets/course_form.dart';
import '../widgets/previous_record_fields.dart';
import '../widgets/result_card.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  final List<Course> _courses = [];
  AcademicRecord? _previous;

  @override
  bool get wantKeepAlive => true;

  void _addCourse(Course course) {
    setState(() => _courses.add(course));
  }

  void _removeCourse(Course course) {
    setState(() => _courses.remove(course));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${course.code} removed')));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AdaptiveTabLayout(
      primary: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultCard(courses: _courses, previous: _previous),
          const SizedBox(height: 24),
          CourseForm(onSubmit: _addCourse),
          const SizedBox(height: 16),
          PreviousRecordFields(
            onChanged: (record) => setState(() => _previous = record),
          ),
        ],
      ),
      secondary: _CourseList(courses: _courses, onRemove: _removeCourse),
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({required this.courses, required this.onRemove});

  final List<Course> courses;
  final ValueChanged<Course> onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Courses',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          Text(
            'Courses you add will be listed here.',
            style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
          )
        else
          Card(
            child: Column(
              children: [
                for (final course in courses) ...[
                  ListTile(
                    contentPadding: const EdgeInsets.only(left: 16, right: 8),
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        course.grade.label,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      course.code,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${course.units} ${course.units == 1 ? 'unit' : 'units'}, '
                      '${course.qualityPoints} points',
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove ${course.code}',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => onRemove(course),
                    ),
                  ),
                  if (!identical(course, courses.last))
                    const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
