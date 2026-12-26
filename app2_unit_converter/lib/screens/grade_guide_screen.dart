import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import '../utils/count_text.dart';
import '../widgets/cobalt_app_bar.dart';
import '../widgets/grade_badge.dart';
import '../widgets/settings_section.dart';

class GradeGuideScreen extends StatelessWidget {
  const GradeGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CobaltAppBar(title: 'Grade guide'),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  SettingsSection(
                    title: 'Grades and points',
                    children: [
                      for (final (index, grade) in Grade.values.indexed)
                        _GuideRow(
                          leading: GradeBadge(grade: grade),
                          title: index == 0
                              ? '${grade.minimumScore} to 100'
                              : '${grade.minimumScore} to '
                                    '${Grade.values[index - 1].minimumScore - 1}',
                          value: countText(grade.points, 'point'),
                        ),
                    ],
                  ),
                  SettingsSection(
                    title: 'Class of degree',
                    children: [
                      for (final (index, item)
                          in GpaCalculator.degreeClasses.indexed)
                        _GuideRow(
                          title: item.name,
                          value: _range(index, item.minimum),
                        ),
                    ],
                  ),
                  const SettingsSection(
                    title: 'How GPA is worked out',
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Multiply each course\'s units by its grade points and '
                          'add them up. Divide the total by all the units.\n\n'
                          'CGPA does the same for every semester so far.',
                          style: TextStyle(fontSize: 16, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _range(int index, double minimum) {
    final maximum = index == 0
        ? GpaCalculator.maxPoint
        : GpaCalculator.degreeClasses[index - 1].minimum - 0.01;
    return '${minimum.toStringAsFixed(2)} to ${maximum.toStringAsFixed(2)}';
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.title, required this.value, this.leading});

  final Widget? leading;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final badge = leading;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (badge != null) ...[badge, const SizedBox(width: 16)],
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(title, style: const TextStyle(fontSize: 17)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
