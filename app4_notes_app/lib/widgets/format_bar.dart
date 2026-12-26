import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/note_format.dart';

class FormatBar extends StatelessWidget {
  const FormatBar({
    super.key,
    required this.controller,
    required this.history,
    required this.onChanged,
    required this.onClosed,
  });

  final NoteTextController controller;
  final UndoHistoryController history;
  final VoidCallback onChanged;
  final VoidCallback onClosed;

  void _apply(TextEditingValue value) {
    controller.value = value;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder(
            valueListenable: history,
            builder: (context, value, _) => _FormatButton(
              tooltip: 'Undo',
              icon: Icons.undo_rounded,
              onPressed: value.canUndo ? history.undo : null,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: history,
            builder: (context, value, _) => _FormatButton(
              tooltip: 'Redo',
              icon: Icons.redo_rounded,
              onPressed: value.canRedo ? history.redo : null,
            ),
          ),
          _FormatButton(
            tooltip: 'Heading',
            icon: Icons.title_rounded,
            onPressed: () => _apply(
              NoteFormat.toggleLine(controller.value, NoteFormat.heading),
            ),
          ),
          _FormatButton(
            tooltip: 'Bold',
            icon: Icons.format_bold_rounded,
            onPressed: () => _apply(NoteFormat.toggleBold(controller.value)),
          ),
          _FormatButton(
            tooltip: 'Bullet list',
            icon: Icons.format_list_bulleted_rounded,
            onPressed: () => _apply(
              NoteFormat.toggleLine(controller.value, NoteFormat.bullet),
            ),
          ),
          _FormatButton(
            tooltip: 'Show colours',
            icon: Icons.palette_outlined,
            onPressed: onClosed,
          ),
        ],
      ),
    );
  }
}

class _FormatButton extends StatelessWidget {
  const _FormatButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: IconButton(
        tooltip: tooltip,
        color: AppColors.ink,
        disabledColor: AppColors.ink.withValues(alpha: 0.3),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}
