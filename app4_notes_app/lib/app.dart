import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/archive_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/deleted_notes_screen.dart';
import 'screens/home_screen.dart';
import 'state/note_store.dart';
import 'state/settings_store.dart';
import 'theme/app_theme.dart';

class OfflineNotesApp extends StatelessWidget {
  const OfflineNotesApp({
    super.key,
    required this.store,
    required this.settings,
  });

  final NoteStore store;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'Offline Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        home: AppShell(
          pages: [
            (
              icon: Icons.sticky_note_2_outlined,
              selectedIcon: Icons.sticky_note_2_rounded,
              label: 'Notes',
              build: (_) => HomeScreen(store: store, settings: settings),
            ),
            (
              icon: Icons.calendar_month_outlined,
              selectedIcon: Icons.calendar_month_rounded,
              label: 'Calendar',
              build: (_) => CalendarScreen(store: store),
            ),
            (
              icon: Icons.archive_outlined,
              selectedIcon: Icons.archive_rounded,
              label: 'Archive',
              build: (_) => ArchiveScreen(store: store),
            ),
            (
              icon: Icons.delete_outline_rounded,
              selectedIcon: Icons.delete_rounded,
              label: 'Deleted',
              build: (_) => DeletedNotesScreen(store: store),
            ),
          ],
        ),
      ),
    );
  }
}
