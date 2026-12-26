import 'package:material_ui/material_ui.dart';

import 'settings_section.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.app, required this.detail});

  static const _version = '1.3.0';

  final String app;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'About',
      children: [
        SettingsTile(
          icon: Icons.info_outline_rounded,
          title: '$app $_version',
          detail: detail,
        ),
        const SettingsTile(
          icon: Icons.code_rounded,
          title: 'Made by Adhazor Daniel',
          detail: '24/10MSC026, for TAU-CSC 307',
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          title: 'Licences',
          detail: 'Open source code used in this app',
          onTap: () => showLicensePage(
            context: context,
            applicationName: app,
            applicationVersion: _version,
          ),
        ),
      ],
    );
  }
}
