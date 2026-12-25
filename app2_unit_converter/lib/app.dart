import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'state/cgpa_store.dart';
import 'theme/app_theme.dart';

class StudentToolsApp extends StatelessWidget {
  const StudentToolsApp({super.key, required this.store});

  final CgpaStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit & CGPA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomeScreen(store: store),
    );
  }
}
