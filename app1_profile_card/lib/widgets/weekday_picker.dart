import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/class_times.dart';

class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.busyDays = const {},
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final Set<int> busyDays;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        for (final (index, name) in weekdayNames.indexed)
          Expanded(
            child: _DayOption(
              name: name,
              isSelected: selected == index + 1,
              isBusy: busyDays.contains(index + 1),
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(index + 1);
              },
            ),
          ),
      ],
    );
  }
}

class _DayOption extends StatelessWidget {
  const _DayOption({
    required this.name,
    required this.isSelected,
    required this.isBusy,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      excludeSemantics: true,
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
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name.substring(0, 3),
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isBusy) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: foreground,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
