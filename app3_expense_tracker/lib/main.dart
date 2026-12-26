import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/budget_storage.dart';
import 'services/settings_storage.dart';
import 'state/budget_store.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = BudgetStore(BudgetStorage())..load();
  final settings = SettingsStore(SettingsStorage());
  await settings.load();
  runApp(HolidayBudgetApp(store: store, settings: settings));
}
