import 'package:material_ui/material_ui.dart';

class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.count,
    required this.arePinned,
    required this.onPinned,
    required this.onLabelled,
    required this.onArchived,
    required this.onDeleted,
    required this.onClosed,
  });

  final int count;
  final bool arePinned;
  final VoidCallback onPinned;
  final VoidCallback onLabelled;
  final VoidCallback onArchived;
  final VoidCallback onDeleted;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasNotes = count > 0;
    return ColoredBox(
      color: scheme.primary,
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: scheme.onPrimary,
            disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.4),
          ),
        ),
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Stop selecting',
                onPressed: onClosed,
                icon: const Icon(Icons.close_rounded),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$count selected',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: arePinned ? 'Unpin selected' : 'Pin selected',
                onPressed: hasNotes ? onPinned : null,
                icon: Icon(
                  arePinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Label selected',
                onPressed: hasNotes ? onLabelled : null,
                icon: const Icon(Icons.label_outline_rounded),
              ),
              IconButton(
                tooltip: 'Archive selected',
                onPressed: hasNotes ? onArchived : null,
                icon: const Icon(Icons.archive_outlined),
              ),
              IconButton(
                tooltip: 'Delete selected',
                onPressed: hasNotes ? onDeleted : null,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
