import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'state/budget_store.dart';
import 'theme/app_theme.dart';

class HolidayBudgetApp extends StatelessWidget {
  const HolidayBudgetApp({super.key, required this.store});

  final BudgetStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Holiday Budget',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomeScreen(store: store),
    );
  }
}
