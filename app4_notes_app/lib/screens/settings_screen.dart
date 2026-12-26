import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';
import '../services/note_storage.dart';
import '../state/note_store.dart';
import '../state/settings_store.dart';
import '../widgets/about_section.dart';
import '../widgets/data_section.dart';
import '../widgets/theme_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.settings,
  });

  static const _backup = BackupService(
    app: 'offline-notes',
    keys: NoteStorage.keys,
  );

  final NoteStore store;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  ListenableBuilder(
                    listenable: settings,
                    builder: (context, _) => ThemeSection(
                      mode: settings.themeMode,
                      onChanged: settings.setThemeMode,
                    ),
                  ),
                  DataSection(
                    backup: _backup,
                    eraseMessage: 'Every note will be removed, including the deleted ones.',
                    onChanged: store.load,
                  ),
                  const AboutSection(
                    app: 'Offline Notes',
                    detail: 'Notes and lists that stay on your phone',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
