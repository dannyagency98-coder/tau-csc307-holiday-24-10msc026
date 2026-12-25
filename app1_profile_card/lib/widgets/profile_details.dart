import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import 'contact_card.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({
    super.key,
    required this.student,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final Student student;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          student.bio,
          style: TextStyle(fontSize: 18, height: 1.5, color: scheme.onSurface),
        ),
        const SizedBox(height: 28),
        ContactCard(student: student),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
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
        ),
      ],
    );
  }
}
