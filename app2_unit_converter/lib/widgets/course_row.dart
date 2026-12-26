import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../utils/count_text.dart';
import 'grade_badge.dart';

class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.onTap,
    required this.onRemove,
  });

  final Course course;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  String get _summary {
    final Course(:units, :qualityPoints, :score) = course;
    return [
      countText(units, 'unit'),
      countText(qualityPoints, 'point'),
      if (score != null) 'scored $score',
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              children: [
                GradeBadge(grade: course.grade),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.code,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _summary,
                        style: TextStyle(
                          fontSize: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${course.code}',
                  color: scheme.onSurfaceVariant,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
