import 'package:material_ui/material_ui.dart';

class ThemeSwitchCard extends StatelessWidget {
  const ThemeSwitchCard({
    super.key,
    required this.isDarkMode,
    required this.onChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        value: isDarkMode,
        onChanged: onChanged,
        secondary: Icon(
          isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text(
          'Dark mode',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
