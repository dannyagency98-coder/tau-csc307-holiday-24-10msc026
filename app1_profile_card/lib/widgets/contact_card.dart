import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../services/contact_launcher.dart';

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
            uri: ContactLauncher.email(student),
          ),
          const Divider(height: 1, indent: 56),
          _ContactTile(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: student.phone,
            uri: ContactLauncher.phone(student),
          ),
          const Divider(height: 1, indent: 56),
          _ContactTile(
            icon: Icons.code_rounded,
            label: 'GitHub',
            value: student.github,
            uri: ContactLauncher.github(student),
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
    required this.uri,
  });

  final IconData icon;
  final String label;
  final String value;
  final Uri uri;

  void _show(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final isOpened = await ContactLauncher.open(uri);
    if (!isOpened) _show(messenger, 'No app on this phone can open that');
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    _show(messenger, '$label copied');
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
      subtitle: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      trailing: IconButton(
        tooltip: 'Copy $label',
        color: scheme.onSurfaceVariant,
        onPressed: () => _copy(context),
        icon: const Icon(Icons.copy_rounded, size: 20),
      ),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      onTap: () => _open(context),
    );
  }
}
