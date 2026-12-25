import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/note_storage.dart';
import 'state/note_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NoteStore(NoteStorage())..load();
  runApp(OfflineNotesApp(store: store));
}
