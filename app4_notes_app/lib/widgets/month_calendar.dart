import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calendar_month.dart';
import '../models/note.dart';
import '../utils/due_date.dart';

class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.notesOn,
    required this.onSelected,
    required this.onMonthChanged,
  });

  final CalendarMonth month;
  final DateTime selected;
  final List<Note> Function(DateTime day) notesOn;
  final ValueChanged<DateTime> onSelected;
  final ValueChanged<CalendarMonth> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy').format(month.firstDay),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => onMonthChanged(month.shifted(-1)),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => onMonthChanged(month.shifted(1)),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final letter in 'MTWTFSS'.split(''))
                    Expanded(
                      child: Center(
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (final week in month.weeks)
                Row(
                  children: [
                    for (final day in week)
                      Expanded(
                        child: day == null
                            ? const SizedBox.shrink()
                            : _DayCell(
                                day: day,
                                notes: notesOn(day),
                                isSelected: day == selected,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  onSelected(day);
                                },
                              ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.notes,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final List<Note> notes;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = day == dateOnly(DateTime.now());
    final label = DateFormat('EEEE d MMMM').format(day);

    return Semantics(
      button: true,
      selected: isSelected,
      label: notes.isEmpty ? label : '$label, ${notes.length} due',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : null,
            borderRadius: BorderRadius.circular(12),
            border: isToday
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? scheme.onPrimary : null,
                  ),
                ),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    for (final note in notes.take(3))
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: note.color.paper,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
