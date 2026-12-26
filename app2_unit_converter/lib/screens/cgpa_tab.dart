import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import '../services/share_service.dart';
import '../state/cgpa_store.dart';
import '../theme/app_theme.dart';
import '../utils/count_text.dart';
import '../widgets/course_row.dart';
import '../widgets/course_sheet.dart';
import '../widgets/finish_sheet.dart';
import '../widgets/form_sheet.dart';
import '../widgets/gpa_gauge.dart';
import '../widgets/previous_record_sheet.dart';
import '../widgets/record_card.dart';
import '../widgets/split_panel.dart';
import '../widgets/target_card.dart';
import '../widgets/target_sheet.dart';
import 'grade_guide_screen.dart';
import 'semesters_screen.dart';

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
    final name = await showFormSheet<String>(
      context,
      FinishSheet(suggestedName: 'Semester ${store.semesters.length + 1}'),
    );
    if (name == null) return;
    await store.finishSemester(name);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 6),
          content: Text('$name finished'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: store.reopenLastSemester,
          ),
        ),
      );
  }

  void _openSemesters(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => SemestersScreen(store: store)),
    );
  }

  void _openGuide(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const GradeGuideScreen()),
    );
  }

  void _share(BuildContext context) {
    ShareService.text(
      context,
      GpaCalculator.summary(
        store.courses,
        result: store.result,
        previous: store.previous,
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
    final semesterCount = store.semesters.length;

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
        const SizedBox(height: 16),
        for (final course in store.courses)
          CourseRow(
            key: ValueKey(course.id),
            course: course,
            onTap: () => _openCourse(context, course),
            onRemove: () => _remove(context, course),
          ),
        if (store.courses.isNotEmpty) const SizedBox(height: 6),
        RecordCard(
          actions: [
            if (store.courses.isNotEmpty)
              RecordAction(
                icon: Icons.done_all_rounded,
                title: 'Finish semester',
                detail: 'Save these and start fresh',
                onTap: () => _finishSemester(context),
              ),
            if (semesterCount > 0)
              RecordAction(
                icon: Icons.show_chart_rounded,
                title: 'Semesters',
                detail: '${countText(semesterCount, 'semester')} finished',
                onTap: () => _openSemesters(context),
              ),
            RecordAction(
              icon: Icons.history_edu_rounded,
              title: 'Previous CGPA',
              detail: previous == null
                  ? 'Add it to include earlier semesters'
                  : '${previous.cgpa.toStringAsFixed(2)} over '
                        '${countText(previous.units, 'unit')}',
              onTap: () => _openPreviousRecord(context),
            ),
            RecordAction(
              icon: Icons.menu_book_rounded,
              title: 'Grade guide',
              detail: 'Scores, points and classes of degree',
              onTap: () => _openGuide(context),
            ),
            if (store.hasResult)
              RecordAction(
                icon: Icons.ios_share_rounded,
                title: 'Share my result',
                detail: 'Send it as a message',
                onTap: () => _share(context),
              ),
          ],
        ),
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
