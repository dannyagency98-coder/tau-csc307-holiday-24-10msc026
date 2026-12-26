import 'package:material_ui/material_ui.dart';

import '../models/card_design.dart';
import 'design_picker.dart';

class AppearanceCard extends StatelessWidget {
  const AppearanceCard({
    super.key,
    required this.design,
    required this.isDarkMode,
    required this.onDesignChanged,
    required this.onThemeChanged,
  });

  final CardDesign design;
  final bool isDarkMode;
  final ValueChanged<CardDesign> onDesignChanged;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            value: isDarkMode,
            onChanged: onThemeChanged,
            secondary: Icon(
              isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: scheme.primary,
            ),
            title: const Text(
              'Dark mode',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
            child: DesignPicker(selected: design, onSelected: onDesignChanged),
          ),
        ],
      ),
    );
  }
}
