import 'package:material_ui/material_ui.dart';

import '../models/class_session.dart';
import '../state/school_store.dart';
import '../utils/class_times.dart';
import '../widgets/class_card.dart';
import '../widgets/class_sheet.dart';
import '../widgets/empty_message.dart';
import '../widgets/form_sheet.dart';
import '../widgets/weekday_picker.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key, required this.store});

  final SchoolStore store;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  late var _weekday =
      _store.nextClass(DateTime.now())?.session.weekday ??
      DateTime.now().weekday;

  SchoolStore get _store => widget.store;

  Future<void> _edit([ClassSession? session]) async {
    final result = await showFormSheet<ClassSession>(
      context,
      ClassSheet(
        sessions: _store.sessions,
        weekday: _weekday,
        session: session,
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _weekday = result.weekday);
    await _store.saveSession(result);
  }

  void _remove(ClassSession session) {
    _store.removeSession(session);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('${session.course} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.saveSession(session),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timetable')),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: _buildDay(),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDay() {
    final sessions = _store.sessionsOn(_weekday);
    final day = weekdayNames[_weekday - 1];
    return [
      WeekdayPicker(
        selected: _weekday,
        busyDays: _store.sessions.map((session) => session.weekday).toSet(),
        onSelected: (weekday) => setState(() => _weekday = weekday),
      ),
      const SizedBox(height: 24),
      if (sessions.isEmpty)
        EmptyMessage(
          title: 'No classes on $day',
          detail: 'Your next class shows on your profile.',
        )
      else ...[
        Text(
          day,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
      ],
      for (final session in sessions)
        ClassCard(
          key: ValueKey(session.id),
          session: session,
          onTap: () => _edit(session),
          onRemove: () => _remove(session),
        ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _edit,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add a class'),
      ),
    ];
  }
}
