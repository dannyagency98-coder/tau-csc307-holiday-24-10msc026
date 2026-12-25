import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../widgets/contact_card.dart';
import '../widgets/student_id_card.dart';
import '../widgets/theme_switch_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.student,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  static const _wideBreakpoint = 760.0;

  final Student student;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final details = _ProfileDetails(
      student: student,
      isDarkMode: isDarkMode,
      onThemeChanged: onThemeChanged,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _wideBreakpoint;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 960 : 480),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: StudentIdCard(student: student)),
                            const SizedBox(width: 32),
                            Expanded(child: details),
                          ],
                        )
                      : Column(
                          children: [
                            StudentIdCard(student: student),
                            const SizedBox(height: 28),
                            details,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({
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
        const _SectionTitle('About'),
        Text(
          student.bio,
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        const _SectionTitle('Contact'),
        ContactCard(student: student),
        const SizedBox(height: 28),
        const _SectionTitle('Appearance'),
        ThemeSwitchCard(isDarkMode: isDarkMode, onChanged: onThemeChanged),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}
