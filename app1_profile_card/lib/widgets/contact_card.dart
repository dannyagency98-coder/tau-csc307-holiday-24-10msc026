import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../services/contact_launcher.dart';
import 'contact_tile.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ContactTile(
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: student.email,
            uri: ContactLauncher.email(student),
          ),
          const Divider(height: 1, indent: 56),
          ContactTile(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: student.phone,
            uri: ContactLauncher.phone(student.phone),
          ),
          const Divider(height: 1, indent: 56),
          ContactTile(
            icon: Icons.code_rounded,
            label: 'GitHub',
            value: student.github,
            uri: ContactLauncher.github(student),
          ),
        ],
      ),
    );
  }
}
