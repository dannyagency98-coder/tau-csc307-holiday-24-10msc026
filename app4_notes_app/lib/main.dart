import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/note_storage.dart';
import 'services/settings_storage.dart';
import 'state/note_store.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NoteStore(NoteStorage())..load();
  final settings = SettingsStore(SettingsStorage());
  await settings.load();
  runApp(OfflineNotesApp(store: store, settings: settings));
}
