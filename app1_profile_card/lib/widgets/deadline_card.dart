import 'package:material_ui/material_ui.dart';

import '../models/deadline.dart';
import '../utils/deadline_format.dart';

class DeadlineCard extends StatelessWidget {
  const DeadlineCard({
    super.key,
    required this.deadline,
    required this.onTap,
    required this.onToggled,
    required this.onRemove,
  });

  final Deadline deadline;
  final VoidCallback onTap;
  final VoidCallback onToggled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Deadline(:title, :kind, :date, :isDone) = deadline;
    final daysLeft = deadline.daysLeft(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 4, 12),
            child: Row(
              children: [
                Checkbox(
                  semanticLabel: 'Finished $title',
                  value: isDone,
                  onChanged: (_) => onToggled(),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDone ? scheme.onSurfaceVariant : null,
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (!isDone)
                        Text(
                          formatDaysLeft(daysLeft),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: daysLeft < 0 ? scheme.error : scheme.primary,
                          ),
                        ),
                      Text(
                        '${kind.label}, ${formatDeadlineDate(context, date)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove $title',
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
