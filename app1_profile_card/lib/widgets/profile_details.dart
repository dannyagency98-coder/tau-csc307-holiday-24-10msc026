import 'package:material_ui/material_ui.dart';

import '../models/card_design.dart';
import '../models/student.dart';
import 'contact_card.dart';
import 'design_picker.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({
    super.key,
    required this.student,
    required this.design,
    required this.isDarkMode,
    required this.onDesignChanged,
    required this.onThemeChanged,
  });

  final Student student;
  final CardDesign design;
  final bool isDarkMode;
  final ValueChanged<CardDesign> onDesignChanged;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const SizedBox(height: 16),
        DesignPicker(selected: design, onSelected: onDesignChanged),
        const SizedBox(height: 24),
        Text(
          student.bio,
          style: TextStyle(fontSize: 18, height: 1.5, color: scheme.onSurface),
        ),
        const SizedBox(height: 24),
        ContactCard(student: student),
      ],
    );
  }
}
