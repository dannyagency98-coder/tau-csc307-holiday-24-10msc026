import 'package:material_ui/material_ui.dart';

import '../models/deadline.dart';
import '../utils/deadline_format.dart';

class NextDeadlineCard extends StatelessWidget {
  const NextDeadlineCard({
    super.key,
    required this.deadline,
    required this.onTap,
  });

  final Deadline deadline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final daysLeft = deadline.daysLeft(DateTime.now());
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        leading: Icon(iconForDeadline(deadline.kind), color: scheme.primary),
        title: Text(
          deadline.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          formatDaysLeft(daysLeft),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: daysLeft < 0 ? scheme.error : scheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
