import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/attendance_screen.dart';
import 'screens/deadlines_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/timetable_screen.dart';
import 'state/profile_store.dart';
import 'state/school_store.dart';
import 'theme/app_theme.dart';

class ProfileCardApp extends StatelessWidget {
  const ProfileCardApp({super.key, required this.store, required this.school});

  final ProfileStore store;
  final SchoolStore school;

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
        home: AppShell(
          pages: [
            (
              icon: Icons.badge_outlined,
              selectedIcon: Icons.badge_rounded,
              label: 'My ID',
              build: (openPage) => ProfileScreen(
                store: store,
                school: school,
                onOpenTimetable: () => openPage(1),
                onOpenDeadlines: () => openPage(3),
              ),
            ),
            (
              icon: Icons.calendar_month_outlined,
              selectedIcon: Icons.calendar_month_rounded,
              label: 'Timetable',
              build: (_) => TimetableScreen(store: school),
            ),
            (
              icon: Icons.fact_check_outlined,
              selectedIcon: Icons.fact_check_rounded,
              label: 'Attendance',
              build: (_) => AttendanceScreen(store: school),
            ),
            (
              icon: Icons.flag_outlined,
              selectedIcon: Icons.flag_rounded,
              label: 'Deadlines',
              build: (_) => DeadlinesScreen(store: school),
            ),
          ],
        ),
      ),
    );
  }
}
