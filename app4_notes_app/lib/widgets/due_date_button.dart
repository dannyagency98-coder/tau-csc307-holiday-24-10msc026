import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/due_date.dart';
import 'paper_button.dart';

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
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child!,
      ),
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
          child: PaperButton(
            icon: Icons.event_rounded,
            label: date == null ? 'Add due date' : formatDueDate(date),
            onPressed: () => _pick(context),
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
