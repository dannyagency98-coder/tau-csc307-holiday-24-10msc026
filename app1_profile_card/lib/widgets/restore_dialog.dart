import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';

class RestoreDialog extends StatefulWidget {
  const RestoreDialog({super.key, required this.backup});

  final BackupService backup;

  @override
  State<RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<RestoreDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _restore() {
    final values = widget.backup.read(_controller.text);
    if (values == null) {
      setState(() => _error = 'This is not a backup from this app');
    } else {
      Navigator.pop(context, values);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Restore a backup'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('This replaces everything in the app now.'),
          const SizedBox(height: 16),
          TextField(
            key: const Key('backup-input'),
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: 'Paste your backup here',
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _restore, child: const Text('Restore')),
      ],
    );
  }
}
