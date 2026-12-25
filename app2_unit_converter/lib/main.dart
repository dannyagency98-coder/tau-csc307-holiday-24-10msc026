import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/cgpa_storage.dart';
import 'services/conversion_storage.dart';
import 'state/cgpa_store.dart';
import 'state/conversion_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cgpaStore = CgpaStore(CgpaStorage());
  final conversionStore = ConversionStore(ConversionStorage());
  await Future.wait([cgpaStore.load(), conversionStore.load()]);
  runApp(
    StudentToolsApp(cgpaStore: cgpaStore, conversionStore: conversionStore),
  );
}
