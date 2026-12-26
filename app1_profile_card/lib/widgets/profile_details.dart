import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../state/school_store.dart';
import 'contact_card.dart';
import 'emergency_card.dart';
import 'next_class_card.dart';
import 'next_deadline_card.dart';
import 'section.dart';
import 'shortcut_row.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({
    super.key,
    required this.student,
    required this.school,
    required this.onEdit,
    required this.onOpenTimetable,
    required this.onOpenDeadlines,
    required this.onShareCard,
    required this.onShareContact,
  });

  final Student student;
  final SchoolStore school;
  final VoidCallback onEdit;
  final VoidCallback onOpenTimetable;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onShareCard;
  final VoidCallback onShareContact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: school,
          builder: (context, _) {
            final deadline = school.openDeadlines.firstOrNull;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                NextClassCard(store: school, onTap: onOpenTimetable),
                if (deadline != null)
                  NextDeadlineCard(deadline: deadline, onTap: onOpenDeadlines),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        ShortcutRow(
          shortcuts: [
            (
              icon: Icons.ios_share_rounded,
              label: 'Share card',
              onTap: onShareCard,
            ),
            (
              icon: Icons.qr_code_2_rounded,
              label: 'Contact QR code',
              onTap: onShareContact,
            ),
          ],
        ),
        Section(
          title: 'About me',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                student.bio,
                style: const TextStyle(fontSize: 17, height: 1.5),
              ),
            ),
          ),
        ),
        Section(
          title: 'Contact',
          child: ContactCard(student: student),
        ),
        Section(
          title: 'Emergency',
          child: EmergencyCard(student: student, onEdit: onEdit),
        ),
      ],
    );
  }
}
