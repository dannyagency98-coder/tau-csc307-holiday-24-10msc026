import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/budget_screen.dart';
import 'screens/debts_screen.dart';
import 'screens/home_screen.dart';
import 'screens/report_screen.dart';
import 'state/budget_store.dart';
import 'state/settings_store.dart';
import 'theme/app_theme.dart';
import 'widgets/amount_privacy.dart';

class HolidayBudgetApp extends StatelessWidget {
  const HolidayBudgetApp({
    super.key,
    required this.store,
    required this.settings,
  });

  final BudgetStore store;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'Holiday Budget',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        builder: (context, child) =>
            AmountPrivacy(isHidden: settings.hidesAmounts, child: child!),
        home: AppShell(
          pages: [
            (
              icon: Icons.account_balance_wallet_outlined,
              selectedIcon: Icons.account_balance_wallet_rounded,
              label: 'Home',
              build: (openPage) => HomeScreen(
                store: store,
                settings: settings,
                onOpenBudgets: () => openPage(1),
              ),
            ),
            (
              icon: Icons.speed_outlined,
              selectedIcon: Icons.speed_rounded,
              label: 'Budgets',
              build: (_) => BudgetScreen(store: store),
            ),
            (
              icon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart_rounded,
              label: 'Report',
              build: (_) => ReportScreen(store: store),
            ),
            (
              icon: Icons.handshake_outlined,
              selectedIcon: Icons.handshake_rounded,
              label: 'Owed',
              build: (_) => DebtsScreen(store: store),
            ),
          ],
        ),
      ),
    );
  }
}
