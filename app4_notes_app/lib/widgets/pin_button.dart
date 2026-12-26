import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PinButton extends StatelessWidget {
  const PinButton({
    super.key,
    required this.isPinned,
    required this.onPressed,
    this.color = AppColors.ink,
  });

  final bool isPinned;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isPinned ? 'Unpin' : 'Pin',
      onPressed: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      icon: Icon(
        isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
        size: 20,
        color: isPinned ? color : color.withValues(alpha: 0.7),
      ),
    );
  }
}
