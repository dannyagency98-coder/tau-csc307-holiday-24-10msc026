import 'package:material_ui/material_ui.dart';

import '../models/course.dart';

class GradeBadge extends StatelessWidget {
  const GradeBadge({super.key, required this.grade, this.size = 48});

  final Grade grade;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        grade.label,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size * 0.58,
          height: 1,
          fontWeight: FontWeight.w800,
          color: scheme.primary,
        ),
      ),
    );
  }
}
