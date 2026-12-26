import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/class_session.dart';
import '../utils/validators.dart';
import 'form_sheet.dart';
import 'time_button.dart';
import 'weekday_picker.dart';

class ClassSheet extends StatefulWidget {
  const ClassSheet({
    super.key,
    required this.sessions,
    required this.weekday,
    this.session,
  });

  final List<ClassSession> sessions;
  final int weekday;
  final ClassSession? session;

  @override
  State<ClassSheet> createState() => _ClassSheetState();
}

class _ClassSheetState extends State<ClassSheet> {
  static const _lastMinute = 24 * 60 - 1;

  final _formKey = GlobalKey<FormState>();
  late final _course = TextEditingController(text: widget.session?.course);
  late final _venue = TextEditingController(text: widget.session?.venue);
  late final String _id =
      widget.session?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
  late var _weekday = widget.session?.weekday ?? widget.weekday;
  late var _start = widget.session?.start ?? 9 * 60;
  late var _end = widget.session?.end ?? 11 * 60;
  String? _problem;

  @override
  void dispose() {
    _course.dispose();
    _venue.dispose();
    super.dispose();
  }

  void _setStart(int minutes) {
    setState(() {
      final length = _end - _start;
      _start = minutes;
      if (_end <= _start) _end = (_start + length).clamp(0, _lastMinute);
      _problem = null;
    });
  }

  void _setEnd(int minutes) {
    setState(() {
      _end = minutes;
      _problem = null;
    });
  }

  void _setWeekday(int weekday) {
    setState(() {
      _weekday = weekday;
      _problem = null;
    });
  }

  String? _findProblem(ClassSession session) {
    if (session.end <= session.start) return 'The class must end later';
    for (final other in widget.sessions) {
      if (session.clashesWith(other)) {
        return 'This clashes with ${other.course}';
      }
    }
    return null;
  }

  void _save() {
    final isValid = _formKey.currentState!.validate();
    final session = ClassSession(
      id: _id,
      course: _course.text.trim().toUpperCase(),
      venue: _venue.text.trim(),
      weekday: _weekday,
      start: _start,
      end: _end,
    );
    setState(() => _problem = _findProblem(session));
    if (isValid && _problem == null) Navigator.pop(context, session);
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    final isNew = widget.session == null;
    return FormSheet(
      formKey: _formKey,
      title: isNew ? 'Add a class' : 'Edit class',
      children: [
        TextFormField(
          key: const Key('class-course'),
          controller: _course,
          autofocus: isNew,
          validator: Validators.required,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(24)],
          decoration: const InputDecoration(labelText: 'Course code'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('class-venue'),
          controller: _venue,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(40)],
          decoration: const InputDecoration(labelText: 'Venue (optional)'),
        ),
        const SizedBox(height: 16),
        WeekdayPicker(selected: _weekday, onSelected: _setWeekday),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TimeButton(
                label: 'Starts',
                minutes: _start,
                onChanged: _setStart,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TimeButton(
                label: 'Ends',
                minutes: _end,
                onChanged: _setEnd,
              ),
            ),
          ],
        ),
        if (problem != null) ...[
          const SizedBox(height: 10),
          Text(
            problem,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _save,
          child: Text(isNew ? 'Add class' : 'Save changes'),
        ),
      ],
    );
  }
}
