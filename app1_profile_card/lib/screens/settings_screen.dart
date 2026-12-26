import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';
import '../services/profile_storage.dart';
import '../services/school_storage.dart';
import '../state/profile_store.dart';
import '../state/school_store.dart';
import '../widgets/about_section.dart';
import '../widgets/appearance_card.dart';
import '../widgets/data_section.dart';
import '../widgets/section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store, required this.school});

  static const _backup = BackupService(
    app: 'student-id',
    keys: [...ProfileStorage.keys, ...SchoolStorage.keys],
  );

  final ProfileStore store;
  final SchoolStore school;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  ListenableBuilder(
                    listenable: store,
                    builder: (context, _) => Section(
                      title: 'Appearance',
                      child: AppearanceCard(
                        design: store.design,
                        isDarkMode: store.isDarkMode,
                        onDesignChanged: store.setDesign,
                        onThemeChanged: store.setDarkMode,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  DataSection(
                    backup: _backup,
                    eraseMessage:
                        'Your timetable, attendance and deadlines will go, '
                        'and the card returns to its first details.',
                    onChanged: () => Future.wait([store.load(), school.load()]),
                  ),
                  const AboutSection(
                    app: 'Student ID',
                    detail: 'A digital ID card and class planner',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
