import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/card_colors.dart';

class StudentPhoto extends StatelessWidget {
  const StudentPhoto({
    super.key,
    required this.photo,
    required this.initials,
    required this.radius,
  });

  final String? photo;
  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = CardColors.of(context);
    final source = photo;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.accent,
      child: CircleAvatar(
        radius: radius - 5,
        backgroundColor: colors.deep,
        foregroundImage: source == null
            ? null
            : MemoryImage(base64Decode(source)),
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: AppColors.paper,
            fontSize: radius * 0.72,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
