import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'state/cgpa_store.dart';
import 'state/conversion_store.dart';
import 'state/settings_store.dart';
import 'theme/app_theme.dart';

class StudentToolsApp extends StatelessWidget {
  const StudentToolsApp({
    super.key,
    required this.cgpaStore,
    required this.conversionStore,
    required this.settings,
  });

  final CgpaStore cgpaStore;
  final ConversionStore conversionStore;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'Unit & CGPA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        home: HomeScreen(
          cgpaStore: cgpaStore,
          conversionStore: conversionStore,
          settings: settings,
        ),
      ),
    );
  }
}
