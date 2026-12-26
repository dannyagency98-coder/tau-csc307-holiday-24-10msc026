import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calendar_month.dart';
import '../state/note_store.dart';
import '../utils/due_date.dart';
import '../widgets/month_calendar.dart';
import '../widgets/note_row.dart';
import 'note_actions.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final NoteStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late var _selected = dateOnly(DateTime.now());
  late var _month = CalendarMonth.of(_selected);

  NoteStore get _store => widget.store;

  void _showMonth(CalendarMonth month) {
    final today = dateOnly(DateTime.now());
    setState(() {
      _month = month;
      _selected = month.contains(today) ? today : month.firstDay;
    });
  }

  void _showDay(DateTime day) {
    setState(() {
      _selected = day;
      _month = CalendarMonth.of(day);
    });
  }

  Future<void> _addNote() async {
    final saved = await openNote(context, _store, dueDate: _selected);
    final dueDate = saved?.dueDate;
    if (dueDate != null && mounted) _showDay(dueDate);
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          if (_selected != today)
            TextButton(
              onPressed: () => _showDay(today),
              child: const Text('Today'),
            ),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _addNote,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Add for this day'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                MonthCalendar(
                  month: _month,
                  selected: _selected,
                  notesOn: _store.dueOn,
                  onSelected: _showDay,
                  onMonthChanged: _showMonth,
                ),
                const SizedBox(height: 24),
                Text(
                  DateFormat('EEEE, d MMMM').format(_selected),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ..._buildNotes(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNotes() {
    final notes = _store.dueOn(_selected);
    if (notes.isEmpty) {
      return [
        Text(
          'Nothing is due on this day.',
          style: TextStyle(
            fontSize: 17,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ];
    }
    return [
      for (final note in notes)
        Padding(
          key: ValueKey(note.id),
          padding: const EdgeInsets.only(bottom: 10),
          child: NoteRow(
            note: note,
            onTap: () => openNote(context, _store, note: note),
            onToggleDone: () => toggleDone(context, _store, note),
            onTogglePinned: () => _store.togglePinned(note),
          ),
        ),
    ];
  }
}
