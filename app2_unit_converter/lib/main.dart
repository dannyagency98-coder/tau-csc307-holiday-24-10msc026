import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/cgpa_storage.dart';
import 'state/cgpa_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = CgpaStore(CgpaStorage());
  await store.load();
  runApp(StudentToolsApp(store: store));
}
