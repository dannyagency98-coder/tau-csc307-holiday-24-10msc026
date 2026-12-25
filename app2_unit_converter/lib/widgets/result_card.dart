import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import 'animated_number.dart';
import 'engraved_pattern.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.courses, required this.previous});

  final List<Course> courses;
  final AcademicRecord? previous;

  @override
  Widget build(BuildContext context) {
    final record = previous;
    final gpa = GpaCalculator.gpa(courses);
    final headline = record == null ? gpa : GpaCalculator.cgpa(courses, record);
    final hasResult = courses.isNotEmpty || record != null;
    const foreground = Colors.white;
    const muted = Color(0xFFC6D0F8);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF1D3FBB),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x591D3FBB),
            blurRadius: 32,
            spreadRadius: -8,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EngravedPattern()),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record == null ? 'Your GPA' : 'Your CGPA',
                  style: const TextStyle(color: muted, fontSize: 15),
                ),
                AnimatedNumber(
                  value: headline,
                  builder: (context, value) => Text(
                    value.toStringAsFixed(2),
                    key: const Key('gpa-value'),
                    style: const TextStyle(
                      color: foreground,
                      fontSize: 64,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  hasResult
                      ? GpaCalculator.classOfDegree(headline)
                      : 'Add a course to begin',
                  style: const TextStyle(
                    color: foreground,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AnimatedNumber(
                    value: headline,
                    builder: (context, value) => LinearProgressIndicator(
                      value: value / GpaCalculator.maxPoint,
                      minHeight: 8,
                      color: const Color(0xFFFFC857),
                      backgroundColor: const Color(0xFF16318F),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  children: [
                    _Stat('Units', '${GpaCalculator.totalUnits(courses)}'),
                    _Stat('Points', '${GpaCalculator.totalPoints(courses)}'),
                    if (record != null)
                      _Stat('This GPA', gpa.toStringAsFixed(2)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label  ',
        style: const TextStyle(color: Color(0xFFC6D0F8), fontSize: 15),
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
