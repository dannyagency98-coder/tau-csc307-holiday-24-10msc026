import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';
import '../theme/card_colors.dart';
import 'id_card_surface.dart';
import 'student_photo.dart';

class IdCardFront extends StatelessWidget {
  const IdCardFront({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final colors = CardColors.of(context);
    return IdCardSurface(
      color: AppColors.paper,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SideStrip(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 52, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StudentPhoto(
                    photo: student.photo,
                    initials: student.initials,
                    radius: 62,
                  ),
                  const Spacer(),
                  Text(
                    student.fullName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 34,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    student.department,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.base,
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1, color: Color(0xFFD8CFB8)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: _Field('Matric no.', student.matricNumber),
                      ),
                      const SizedBox(width: 12),
                      Expanded(flex: 4, child: _Field('Level', student.level)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideStrip extends StatelessWidget {
  const _SideStrip();

  @override
  Widget build(BuildContext context) {
    final colors = CardColors.of(context);
    return Container(
      width: 46,
      color: colors.base,
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.school_rounded, color: colors.accent, size: 24),
          const RotatedBox(
            quarterTurns: 3,
            child: Text(
              'TAU Student',
              style: TextStyle(
                color: AppColors.paper,
                fontSize: 24,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.inkSoft, fontSize: 12),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
