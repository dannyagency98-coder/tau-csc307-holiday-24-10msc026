import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import '../state/cgpa_store.dart';
import '../theme/app_theme.dart';
import '../widgets/course_row.dart';
import '../widgets/course_sheet.dart';
import '../widgets/form_sheet.dart';
import '../widgets/gpa_gauge.dart';
import '../widgets/previous_record_sheet.dart';
import '../widgets/split_panel.dart';
import '../widgets/target_card.dart';
import '../widgets/target_sheet.dart';

class CgpaTab extends StatelessWidget {
  const CgpaTab({super.key, required this.store});

  final CgpaStore store;

  Future<void> _openCourse(BuildContext context, [Course? course]) async {
    final result = await showFormSheet<Course>(
      context,
      CourseSheet(course: course),
    );
    if (result != null) await store.save(result);
  }

  Future<void> _openPreviousRecord(BuildContext context) async {
    final result = await showFormSheet<PreviousRecordResult>(
      context,
      PreviousRecordSheet(record: store.previous),
    );
    if (result != null) await store.setPrevious(result.record);
  }

  Future<void> _openTarget(BuildContext context) async {
    final result = await showFormSheet<TargetResult>(
      context,
      TargetSheet(plan: store.target),
    );
    if (result != null) await store.setTarget(result.plan);
  }

  Future<void> _remove(BuildContext context, Course course) async {
    final messenger = ScaffoldMessenger.of(context);
    final index = await store.remove(course);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('${course.code} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.insert(index, course),
          ),
        ),
      );
  }

  Future<void> _finishSemester(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final courses = store.courses;
    final previous = store.previous;
    await store.finishSemester();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 6),
          content: const Text('Ready for your next semester'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restore(courses, previous),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) =>
          SplitPanel(hero: _buildGauge(), content: _buildCourses(context)),
    );
  }

  Widget _buildGauge() {
    final courses = store.courses;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          GpaGauge(
            value: store.result,
            target: store.target?.cgpa,
            title: store.previous == null ? 'GPA' : 'CGPA',
            caption: store.hasResult
                ? GpaCalculator.classOfDegree(store.result)
                : 'Add your first course',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _Stat('${courses.length}', 'Courses')),
              Expanded(
                child: _Stat('${GpaCalculator.totalUnits(courses)}', 'Units'),
              ),
              Expanded(
                child: _Stat('${GpaCalculator.totalPoints(courses)}', 'Points'),
              ),
              if (store.previous != null)
                Expanded(
                  child: _Stat(
                    courses.isEmpty ? '–' : store.gpa.toStringAsFixed(2),
                    'GPA',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCourses(BuildContext context) {
    final previous = store.previous;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TargetCard(
          plan: store.target,
          requiredGpa: store.requiredGpa,
          onTap: () => _openTarget(context),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _openCourse(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add a course'),
        ),
        const SizedBox(height: 12),
        for (final course in store.courses) ...[
          CourseRow(
            key: ValueKey(course.id),
            course: course,
            onTap: () => _openCourse(context, course),
            onRemove: () => _remove(context, course),
          ),
          const Divider(height: 1),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: () => _openPreviousRecord(context),
          title: const Text(
            'Previous CGPA',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            previous == null
                ? 'Add it to include earlier semesters'
                : '${previous.cgpa.toStringAsFixed(2)} over ${previous.units} units',
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: scheme.primary),
        ),
        if (store.courses.isNotEmpty) ...[
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => _finishSemester(context),
            title: const Text(
              'Finish semester',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Add these courses to your previous CGPA'),
            trailing: Icon(Icons.done_all_rounded, color: scheme.primary),
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: const TextStyle(color: AppColors.sky, fontSize: 14)),
      ],
    );
  }
}
