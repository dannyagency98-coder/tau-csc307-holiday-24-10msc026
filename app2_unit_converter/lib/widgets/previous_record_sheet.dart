import 'package:material_ui/material_ui.dart';

import '../models/academic_record.dart';
import '../services/validators.dart';
import 'form_sheet.dart';

class PreviousRecordResult {
  const PreviousRecordResult(this.record);

  final AcademicRecord? record;
}

class PreviousRecordSheet extends StatefulWidget {
  const PreviousRecordSheet({super.key, this.record});

  final AcademicRecord? record;

  @override
  State<PreviousRecordSheet> createState() => _PreviousRecordSheetState();
}

class _PreviousRecordSheetState extends State<PreviousRecordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _cgpa = TextEditingController(
    text: widget.record?.cgpa.toStringAsFixed(2),
  );
  late final _units = TextEditingController(
    text: widget.record?.units.toString(),
  );

  @override
  void dispose() {
    _cgpa.dispose();
    _units.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PreviousRecordResult(
        AcademicRecord(
          cgpa: Validators.parseNumber(_cgpa.text)!,
          units: int.parse(_units.text.trim()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormSheet(
      formKey: _formKey,
      title: 'Previous CGPA',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('previous-cgpa'),
                controller: _cgpa,
                autofocus: true,
                validator: Validators.previousCgpa,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'CGPA'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: const Key('previous-units'),
                controller: _units,
                validator: Validators.previousUnits,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total units'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Save CGPA')),
        if (widget.record != null)
          TextButton(
            onPressed: () {
              Navigator.pop(context, const PreviousRecordResult(null));
            },
            child: const Text('Remove'),
          ),
      ],
    );
  }
}
