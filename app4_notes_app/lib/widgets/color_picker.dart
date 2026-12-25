import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note_color.dart';
import '../theme/app_theme.dart';

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final NoteColor selected;
  final ValueChanged<NoteColor> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final color in NoteColor.values)
          Expanded(
            child: Tooltip(
              message: color.label,
              child: Semantics(
                button: true,
                selected: color == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(color);
                  },
                  child: SizedBox(
                    height: 48,
                    child: Center(child: _swatch(color)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _swatch(NoteColor color) {
    final isSelected = color == selected;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.paper,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? AppColors.ink
              : AppColors.ink.withValues(alpha: 0.25),
          width: isSelected ? 3 : 1,
        ),
      ),
      child: isSelected
          ? const Icon(Icons.check_rounded, size: 20, color: AppColors.ink)
          : null,
    );
  }
}
