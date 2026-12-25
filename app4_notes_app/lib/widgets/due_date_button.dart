import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/due_date.dart';

class DueDateButton extends StatelessWidget {
  const DueDateButton({
    super.key,
    required this.dueDate,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final today = dateOnly(DateTime.now());
    final current = dueDate ?? today;
    final latest = DateTime(today.year + 5, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: current.isBefore(today) ? current : today,
      lastDate: current.isAfter(latest) ? current : latest,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = dueDate;
    return Row(
      children: [
        Flexible(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: AppColors.ink.withValues(alpha: 0.1),
              padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Bricolage Grotesque',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => _pick(context),
            icon: const Icon(Icons.event_rounded, size: 20),
            label: Text(date == null ? 'Add due date' : formatDueDate(date)),
          ),
        ),
        if (date != null)
          IconButton(
            tooltip: 'Remove due date',
            color: AppColors.ink,
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
      ],
    );
  }
}
