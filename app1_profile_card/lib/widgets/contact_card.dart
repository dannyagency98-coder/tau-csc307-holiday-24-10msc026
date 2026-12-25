import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _ContactTile(
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: student.email,
          ),
          const Divider(height: 1, indent: 56),
          _ContactTile(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: student.phone,
          ),
          const Divider(height: 1, indent: 56),
          _ContactTile(
            icon: Icons.code_rounded,
            label: 'GitHub',
            value: student.github,
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label copied')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: scheme.primary),
      title: Text(
        label,
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      trailing: Icon(
        Icons.copy_rounded,
        size: 18,
        color: scheme.onSurfaceVariant,
        semanticLabel: 'Copy $label',
      ),
      onTap: () => _copy(context),
    );
  }
}
