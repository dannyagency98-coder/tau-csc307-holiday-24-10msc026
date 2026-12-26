import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/validators.dart';
import 'form_sheet.dart';
import 'grade_picker.dart';

class CourseSheet extends StatefulWidget {
  const CourseSheet({super.key, this.course});

  final Course? course;

  @override
  State<CourseSheet> createState() => _CourseSheetState();
}

class _CourseSheetState extends State<CourseSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.course?.code);
  late final _units = TextEditingController(
    text: widget.course?.units.toString(),
  );
  late final _score = TextEditingController(
    text: widget.course?.score?.toString(),
  );
  late var _grade = widget.course?.grade ?? Grade.a;

  @override
  void dispose() {
    _code.dispose();
    _units.dispose();
    _score.dispose();
    super.dispose();
  }

  void _gradeFromScore(String input) {
    final score = int.tryParse(input.trim());
    if (score == null || Validators.score(input) != null) return;
    setState(() => _grade = Grade.fromScore(score));
  }

  void _selectGrade(Grade grade) {
    final score = int.tryParse(_score.text.trim());
    if (score != null && Grade.fromScore(score) != grade) _score.clear();
    setState(() => _grade = grade);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Course(
        id:
            widget.course?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        code: _code.text.trim().toUpperCase(),
        units: int.parse(_units.text.trim()),
        grade: _grade,
        score: int.tryParse(_score.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.course == null;
    return FormSheet(
      formKey: _formKey,
      title: isNew ? 'Add a course' : 'Edit course',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                key: const Key('course-code'),
                controller: _code,
                autofocus: isNew,
                validator: Validators.courseCode,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [LengthLimitingTextInputFormatter(24)],
                decoration: const InputDecoration(labelText: 'Course code'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextFormField(
                key: const Key('course-units'),
                controller: _units,
                validator: Validators.courseUnits,
                keyboardType: TextInputType.number,
                onFieldSubmitted: (_) => _save(),
                inputFormatters: [LengthLimitingTextInputFormatter(4)],
                decoration: const InputDecoration(labelText: 'Units'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('course-score'),
          controller: _score,
          validator: Validators.score,
          onChanged: _gradeFromScore,
          keyboardType: TextInputType.number,
          onFieldSubmitted: (_) => _save(),
          inputFormatters: [LengthLimitingTextInputFormatter(4)],
          decoration: const InputDecoration(
            labelText: 'Score out of 100 (optional)',
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Grade',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        GradePicker(selected: _grade, onSelected: _selectGrade),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _save,
          child: Text(isNew ? 'Add course' : 'Save changes'),
        ),
      ],
    );
  }
}
