import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PaperBadge extends StatelessWidget {
  const PaperBadge({
    super.key,
    required this.icon,
    required this.label,
    this.isStrong = false,
  });

  final IconData icon;
  final String label;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final foreground = isStrong ? Colors.white : AppColors.ink;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: isStrong ? AppColors.ink : AppColors.ink.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
