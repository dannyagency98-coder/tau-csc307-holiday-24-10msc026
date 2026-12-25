import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';
import 'code39_barcode.dart';
import 'engraved_pattern.dart';

class StudentIdCard extends StatelessWidget {
  const StudentIdCard({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x5914532D),
            blurRadius: 32,
            spreadRadius: -8,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EngravedPattern()),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CardHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Avatar(student: student),
                    const SizedBox(height: 20),
                    Text(
                      student.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _CardField(
                            label: 'Department',
                            value: student.department,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: _CardField(
                            label: 'Level',
                            value: student.level,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _MatricStrip(matricNumber: student.matricNumber),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.forestDeep,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: const Row(
        children: [
          Icon(Icons.school_rounded, color: AppColors.ochre, size: 22),
          SizedBox(width: 10),
          Text(
            'TAU',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Student ID',
              textAlign: TextAlign.end,
              style: TextStyle(color: Color(0xFFC9DCCF), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final photo = student.photoAsset;
    return CircleAvatar(
      radius: 50,
      backgroundColor: AppColors.ochre,
      child: CircleAvatar(
        radius: 46,
        backgroundColor: AppColors.paper,
        foregroundImage: photo == null ? null : AssetImage(photo),
        child: Text(
          student.initials,
          style: const TextStyle(
            color: AppColors.forest,
            fontSize: 34,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _CardField extends StatelessWidget {
  const _CardField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFB4CFBD), fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MatricStrip extends StatelessWidget {
  const _MatricStrip({required this.matricNumber});

  final String matricNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paper,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
      child: Column(
        children: [
          Code39Barcode(value: matricNumber, color: AppColors.ink),
          const SizedBox(height: 8),
          Text(
            matricNumber,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
