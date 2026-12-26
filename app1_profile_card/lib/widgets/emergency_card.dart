import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../services/contact_launcher.dart';
import 'contact_tile.dart';

class EmergencyCard extends StatelessWidget {
  const EmergencyCard({super.key, required this.student, required this.onEdit});

  final Student student;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Student(:emergencyName, :emergencyPhone, :bloodGroup) = student;

    if (!student.hasEmergencyDetails) {
      return Card(
        child: ListTile(
          onTap: onEdit,
          leading: Icon(Icons.emergency_rounded, color: scheme.primary),
          title: const Text(
            'Add emergency details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            'A contact and your blood group',
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          if (emergencyPhone.isNotEmpty)
            ContactTile(
              icon: Icons.emergency_rounded,
              label: emergencyName.isEmpty ? 'Call' : 'Call $emergencyName',
              value: emergencyPhone,
              uri: ContactLauncher.phone(emergencyPhone),
            ),
          if (emergencyPhone.isNotEmpty && bloodGroup.isNotEmpty)
            const Divider(height: 1, indent: 56),
          if (bloodGroup.isNotEmpty)
            ListTile(
              leading: Icon(Icons.bloodtype_rounded, color: scheme.primary),
              title: Text(
                'Blood group',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
              subtitle: Text(
                bloodGroup,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
