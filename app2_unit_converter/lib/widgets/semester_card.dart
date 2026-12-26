import 'package:material_ui/material_ui.dart';

import '../models/semester.dart';
import '../utils/count_text.dart';
import 'grade_badge.dart';

class SemesterCard extends StatelessWidget {
  const SemesterCard({super.key, required this.semester, this.onReopen});

  final Semester semester;
  final VoidCallback? onReopen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Semester(:courses, :units, :gpa) = semester;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          title: Text(
            semester.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            'GPA ${gpa.toStringAsFixed(2)}, '
            '${countText(courses.length, 'course')}, '
            '${countText(units, 'unit')}',
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
          children: [
            for (final course in courses)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    GradeBadge(grade: course.grade, size: 34),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        course.code,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      countText(course.units, 'unit'),
                      style: TextStyle(
                        fontSize: 15,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            if (onReopen != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onReopen,
                  icon: const Icon(Icons.undo_rounded, size: 20),
                  label: const Text('Reopen semester'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
