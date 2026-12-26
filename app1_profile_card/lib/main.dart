import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/profile_storage.dart';
import 'services/school_storage.dart';
import 'state/profile_store.dart';
import 'state/school_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProfileStore(ProfileStorage());
  final school = SchoolStore(SchoolStorage());
  await Future.wait([store.load(), school.load()]);
  runApp(ProfileCardApp(store: store, school: school));
}
