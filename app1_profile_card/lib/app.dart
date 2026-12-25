import 'package:material_ui/material_ui.dart';

import 'screens/profile_screen.dart';
import 'state/profile_store.dart';
import 'theme/app_theme.dart';

class ProfileCardApp extends StatelessWidget {
  const ProfileCardApp({super.key, required this.store});

  final ProfileStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'Student ID',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(store.design),
        darkTheme: AppTheme.dark(store.design),
        themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: ProfileScreen(store: store),
      ),
    );
  }
}
