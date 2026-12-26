import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import 'checklist_preview.dart';

class NoteWall extends StatelessWidget {
  const NoteWall({super.key, required this.notes, required this.cardBuilder});

  static const _minColumnWidth = 158.0;
  static const _maxColumns = 3;
  static const _gap = 12.0;

  final List<Note> notes;
  final Widget Function(Note note) cardBuilder;

  int _estimateLines(Note note) {
    final bodyLines = (note.body.length / 20).ceil().clamp(
      0,
      note.isDone ? 2 : 8,
    );
    final listLines =
        math.min(note.checklist.length, ChecklistPreview.maxItems) * 2;
    final badgeLines = note.dueDate == null && note.label == null ? 0 : 2;
    return (note.title.length / 13).ceil() +
        bodyLines +
        listLines +
        badgeLines +
        4;
  }

  List<List<Note>> _arrange(int columnCount) {
    final columns = List.generate(columnCount, (_) => <Note>[]);
    final heights = List.filled(columnCount, 0);
    for (final note in notes) {
      var shortest = 0;
      for (var i = 1; i < columnCount; i++) {
        if (heights[i] < heights[shortest]) shortest = i;
      }
      columns[shortest].add(note);
      heights[shortest] += _estimateLines(note);
    }
    return columns;
  }

  @override
  Widget build(BuildContext context) {
    final columnWidth = MediaQuery.textScalerOf(context).scale(_minColumnWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / columnWidth).floor().clamp(
          1,
          _maxColumns,
        );
        final columns = _arrange(count);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final note in columns[i])
                      Padding(
                        key: ValueKey(note.id),
                        padding: const EdgeInsets.only(bottom: _gap),
                        child: cardBuilder(note),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
