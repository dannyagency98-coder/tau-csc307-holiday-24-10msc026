import 'package:material_ui/material_ui.dart';

import 'settings_section.dart';

class ThemeSection extends StatelessWidget {
  const ThemeSection({super.key, required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Appearance',
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('Phone', maxLines: 1),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light', maxLines: 1),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark', maxLines: 1),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ),
      ],
    );
  }
}
