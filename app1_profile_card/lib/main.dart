import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/profile_storage.dart';
import 'state/profile_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProfileStore(ProfileStorage());
  await store.load();
  runApp(ProfileCardApp(store: store));
}
