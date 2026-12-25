import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/budget_storage.dart';
import 'state/budget_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = BudgetStore(BudgetStorage())..load();
  runApp(HolidayBudgetApp(store: store));
}
