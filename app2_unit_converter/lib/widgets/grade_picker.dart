import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';

class GradePicker extends StatelessWidget {
  const GradePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Grade selected;
  final ValueChanged<Grade> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final grade in Grade.values)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: grade == Grade.f ? 0 : 8),
              child: _GradeOption(
                grade: grade,
                isSelected: grade == selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(grade);
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _GradeOption extends StatelessWidget {
  const _GradeOption({
    required this.grade,
    required this.isSelected,
    required this.onTap,
  });

  final Grade grade;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? scheme.primary : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 68,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    grade.label,
                    key: Key('grade-${grade.label}'),
                    style: TextStyle(
                      color: foreground,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${grade.points}',
                    style: TextStyle(
                      color: isSelected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
