import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/validators.dart';

class CourseForm extends StatefulWidget {
  const CourseForm({super.key, required this.onSubmit});

  final ValueChanged<Course> onSubmit;

  @override
  State<CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<CourseForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _unitsController = TextEditingController();
  final _codeFocus = FocusNode();
  var _grade = Grade.a;

  @override
  void dispose() {
    _codeController.dispose();
    _unitsController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      Course(
        code: _codeController.text.trim().toUpperCase(),
        units: int.parse(_unitsController.text.trim()),
        grade: _grade,
      ),
    );
    _formKey.currentState!.reset();
    _codeController.clear();
    _unitsController.clear();
    setState(() => _grade = Grade.a);
    _codeFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('course-code'),
            controller: _codeController,
            focusNode: _codeFocus,
            validator: Validators.courseCode,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(24)],
            decoration: const InputDecoration(
              labelText: 'Course',
              hintText: 'CSC 307',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('course-units'),
                  controller: _unitsController,
                  validator: Validators.courseUnits,
                  keyboardType: TextInputType.number,
                  onFieldSubmitted: (_) => _submit(),
                  inputFormatters: [LengthLimitingTextInputFormatter(4)],
                  decoration: const InputDecoration(labelText: 'Credit units'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Grade',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Grade>(
                      key: const Key('course-grade'),
                      value: _grade,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(12),
                      items: [
                        for (final grade in Grade.values)
                          DropdownMenuItem(
                            value: grade,
                            child: Text('${grade.label} (${grade.points})'),
                          ),
                      ],
                      onChanged: (grade) {
                        if (grade != null) setState(() => _grade = grade);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add course'),
          ),
        ],
      ),
    );
  }
}
