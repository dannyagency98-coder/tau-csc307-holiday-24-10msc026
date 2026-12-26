import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';
import '../services/cgpa_storage.dart';
import '../services/conversion_storage.dart';
import '../state/cgpa_store.dart';
import '../state/conversion_store.dart';
import '../state/settings_store.dart';
import '../widgets/about_section.dart';
import '../widgets/cobalt_app_bar.dart';
import '../widgets/data_section.dart';
import '../widgets/settings_section.dart';
import '../widgets/theme_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.cgpaStore,
    required this.conversionStore,
  });

  static const _backup = BackupService(
    app: 'unit-cgpa',
    keys: [...CgpaStorage.keys, ...ConversionStorage.keys],
  );

  final SettingsStore settings;
  final CgpaStore cgpaStore;
  final ConversionStore conversionStore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CobaltAppBar(title: 'Settings'),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: SafeArea(
              top: false,
              child: ListenableBuilder(
                listenable: settings,
                builder: (context, _) => Column(
                  children: [
                    ThemeSection(
                      mode: settings.themeMode,
                      onChanged: settings.setThemeMode,
                    ),
                    SettingsSection(
                      title: 'Decimal places',
                      children: [_buildDecimals()],
                    ),
                    DataSection(
                      backup: _backup,
                      eraseMessage:
                          'Your courses, semesters, target and saved '
                          'conversions will be removed.',
                      onChanged: () => Future.wait([
                        cgpaStore.load(),
                        conversionStore.load(),
                      ]),
                    ),
                    const AboutSection(
                      app: 'Unit & CGPA',
                      detail: 'A unit converter and CGPA calculator',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDecimals() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          for (final count in SettingsStore.decimalOptions)
            ButtonSegment(value: count, label: Text('$count')),
        ],
        selected: {settings.decimals},
        onSelectionChanged: (selection) =>
            settings.setDecimals(selection.first),
      ),
    );
  }
}
