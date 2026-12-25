import 'package:material_ui/material_ui.dart';

import '../services/gpa_calculator.dart';
import '../services/validators.dart';

class PreviousRecordFields extends StatefulWidget {
  const PreviousRecordFields({super.key, required this.onChanged});

  final ValueChanged<AcademicRecord?> onChanged;

  @override
  State<PreviousRecordFields> createState() => _PreviousRecordFieldsState();
}

class _PreviousRecordFieldsState extends State<PreviousRecordFields> {
  final _cgpaController = TextEditingController();
  final _unitsController = TextEditingController();

  @override
  void dispose() {
    _cgpaController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  void _notify() {
    final cgpa = Validators.previousCgpa(_cgpaController.text) == null
        ? Validators.parseNumber(_cgpaController.text)
        : null;
    final units = Validators.previousUnits(_unitsController.text) == null
        ? int.tryParse(_unitsController.text.trim())
        : null;
    widget.onChanged(
      cgpa == null || units == null
          ? null
          : AcademicRecord(cgpa: cgpa, units: units),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        maintainState: true,
        shape: const Border(),
        title: const Text(
          'Include previous CGPA',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('previous-cgpa'),
                  controller: _cgpaController,
                  validator: Validators.previousCgpa,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (_) => _notify(),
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
                  controller: _unitsController,
                  validator: Validators.previousUnits,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (_) => _notify(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total units'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
