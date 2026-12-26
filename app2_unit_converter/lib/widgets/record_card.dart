import 'package:material_ui/material_ui.dart';

class RecordCard extends StatelessWidget {
  const RecordCard({super.key, required this.actions});

  final List<RecordAction> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const Divider(height: 1),
            action,
          ],
        ],
      ),
    );
  }
}

class RecordAction extends StatelessWidget {
  const RecordAction({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
      onTap: onTap,
      leading: Icon(icon, color: scheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        detail,
        style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
