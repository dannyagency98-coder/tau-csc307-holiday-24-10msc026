import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';
import '../theme/card_colors.dart';
import 'code39_barcode.dart';
import 'engraved_pattern.dart';
import 'id_card_surface.dart';

class IdCardBack extends StatelessWidget {
  const IdCardBack({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final colors = CardColors.of(context);
    return IdCardSurface(
      color: colors.base,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const EngravedPattern(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 52, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Found this card?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (!student.hasEmergencyDetails) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Please get in touch with its owner.',
                          style: TextStyle(
                            color: colors.soft,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (student.hasEmergencyDetails) ...[
                        _EmergencyLines(student: student),
                        const SizedBox(height: 12),
                      ],
                      _ContactLine(student.phone),
                      const SizedBox(height: 4),
                      _ContactLine(student.email),
                    ],
                  ),
                ),
              ),
              Container(
                color: AppColors.paper,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  children: [
                    Code39Barcode(
                      value: student.matricNumber,
                      color: AppColors.ink,
                      height: 60,
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        student.matricNumber,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmergencyLines extends StatelessWidget {
  const _EmergencyLines({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final Student(:emergencyName, :emergencyPhone, :bloodGroup) = student;
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: CardColors.of(context).accent,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bloodGroup.isNotEmpty) Text('Blood group $bloodGroup'),
          if (emergencyPhone.isNotEmpty)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Emergency: ${[emergencyName, emergencyPhone].join(' ').trim()}',
              ),
            ),
        ],
      ),
    );
  }
}
