import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';
import 'restore_dialog.dart';
import 'settings_section.dart';

class DataSection extends StatelessWidget {
  const DataSection({
    super.key,
    required this.backup,
    required this.eraseMessage,
    required this.onChanged,
  });

  final BackupService backup;
  final String eraseMessage;
  final Future<void> Function() onChanged;

  void _show(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: await backup.create()));
      _show(messenger, 'Backup copied. Paste it somewhere safe.');
    } on PlatformException {
      _show(messenger, 'The backup could not be copied');
    }
  }

  Future<void> _restore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final values = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => RestoreDialog(backup: backup),
    );
    if (values == null) return;
    final previous = backup.read(await backup.create())!;
    try {
      await backup.restore(values);
      await onChanged();
      _show(messenger, 'Backup restored');
    } on Object {
      await backup.restore(previous);
      await onChanged();
      _show(messenger, 'This backup is damaged, so nothing was changed');
    }
  }

  Future<void> _erase(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Erase everything?'),
        content: Text(eraseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Erase'),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;
    await backup.erase();
    await onChanged();
    _show(messenger, 'Everything was erased');
  }

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Your data',
      children: [
        SettingsTile(
          icon: Icons.copy_all_rounded,
          title: 'Copy a backup',
          detail: 'Everything in the app as text',
          onTap: () => _copy(context),
        ),
        SettingsTile(
          icon: Icons.settings_backup_restore_rounded,
          title: 'Restore a backup',
          detail: 'Paste a backup you copied',
          onTap: () => _restore(context),
        ),
        SettingsTile(
          icon: Icons.delete_outline_rounded,
          title: 'Erase everything',
          detail: 'Start again from the beginning',
          color: Theme.of(context).colorScheme.error,
          onTap: () => _erase(context),
        ),
      ],
    );
  }
}
