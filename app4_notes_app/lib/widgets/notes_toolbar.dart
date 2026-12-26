import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note_layout.dart';
import '../models/note_order.dart';

class NotesToolbar extends StatelessWidget {
  const NotesToolbar({
    super.key,
    required this.order,
    required this.layout,
    required this.onOrderChanged,
    required this.onLayoutChanged,
    required this.onSelect,
  });

  final NoteOrder order;
  final NoteLayout layout;
  final ValueChanged<NoteOrder> onOrderChanged;
  final ValueChanged<NoteLayout> onLayoutChanged;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<NoteOrder>(
              tooltip: 'Sort notes',
              initialValue: order,
              onSelected: onOrderChanged,
              position: PopupMenuPosition.under,
              itemBuilder: (_) => [
                for (final option in NoteOrder.values)
                  PopupMenuItem(value: option, child: Text(option.label)),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sort_rounded, size: 20, color: scheme.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        order.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    Icon(Icons.expand_more_rounded, color: scheme.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Select notes',
          color: scheme.primary,
          onPressed: onSelect,
          icon: const Icon(Icons.library_add_check_outlined, size: 22),
        ),
        const SizedBox(width: 4),
        _LayoutSwitch(layout: layout, onChanged: onLayoutChanged),
      ],
    );
  }
}

class _LayoutSwitch extends StatelessWidget {
  const _LayoutSwitch({required this.layout, required this.onChanged});

  final NoteLayout layout;
  final ValueChanged<NoteLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<NoteLayout>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: NoteLayout.boxes,
          tooltip: 'Show as boxes',
          icon: Icon(Icons.grid_view_rounded, size: 20),
        ),
        ButtonSegment(
          value: NoteLayout.list,
          tooltip: 'Show as a list',
          icon: Icon(Icons.view_agenda_rounded, size: 20),
        ),
      ],
      selected: {layout},
      onSelectionChanged: (selection) {
        HapticFeedback.selectionClick();
        onChanged(selection.first);
      },
    );
  }
}
