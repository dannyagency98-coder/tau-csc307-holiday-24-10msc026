import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/validators.dart';
import 'form_sheet.dart';

class FinishSheet extends StatefulWidget {
  const FinishSheet({super.key, required this.suggestedName});

  final String suggestedName;

  @override
  State<FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<FinishSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.suggestedName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FormSheet(
      formKey: _formKey,
      title: 'Finish semester',
      children: [
        Text(
          'Your courses move to your semesters and count towards your CGPA.',
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('semester-name'),
          controller: _name,
          validator: Validators.semesterName,
          textCapitalization: TextCapitalization.sentences,
          onFieldSubmitted: (_) => _save(),
          inputFormatters: [LengthLimitingTextInputFormatter(30)],
          decoration: const InputDecoration(labelText: 'Semester name'),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Finish')),
      ],
    );
  }
}
