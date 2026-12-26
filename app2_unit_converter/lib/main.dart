import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/cgpa_storage.dart';
import 'services/conversion_storage.dart';
import 'services/settings_storage.dart';
import 'state/cgpa_store.dart';
import 'state/conversion_store.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cgpaStore = CgpaStore(CgpaStorage());
  final conversionStore = ConversionStore(ConversionStorage());
  final settings = SettingsStore(SettingsStorage());
  await Future.wait([
    cgpaStore.load(),
    conversionStore.load(),
    settings.load(),
  ]);
  runApp(
    StudentToolsApp(
      cgpaStore: cgpaStore,
      conversionStore: conversionStore,
      settings: settings,
    ),
  );
}
