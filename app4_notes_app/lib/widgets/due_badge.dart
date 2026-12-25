import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/due_date.dart';

class DueBadge extends StatelessWidget {
  const DueBadge({super.key, required this.dueDate, required this.isDone});

  final DateTime dueDate;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final isUrgent = !isDone && dueStatus(dueDate) != DueStatus.upcoming;
    final foreground = isUrgent ? Colors.white : AppColors.ink;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.ink : AppColors.ink.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_rounded, size: 16, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              formatDueBadge(dueDate, isDone: isDone),
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
