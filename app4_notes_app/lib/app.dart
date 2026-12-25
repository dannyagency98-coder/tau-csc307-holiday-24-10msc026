import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'state/note_store.dart';
import 'theme/app_theme.dart';

class OfflineNotesApp extends StatelessWidget {
  const OfflineNotesApp({super.key, required this.store});

  final NoteStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomeScreen(store: store),
    );
  }
}
