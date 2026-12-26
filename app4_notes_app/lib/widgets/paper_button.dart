import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PaperButton extends StatelessWidget {
  const PaperButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.removeTooltip,
    this.onRemove,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final String? removeTooltip;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: AppColors.ink.withValues(alpha: 0.1),
              padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Bricolage Grotesque',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: removeTooltip,
            color: AppColors.ink,
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
      ],
    );
  }
}
