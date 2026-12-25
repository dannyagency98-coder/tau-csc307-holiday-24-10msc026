import 'package:material_ui/material_ui.dart';

import '../models/target_plan.dart';
import '../services/validators.dart';
import 'form_sheet.dart';

class TargetResult {
  const TargetResult(this.plan);

  final TargetPlan? plan;
}

class TargetSheet extends StatefulWidget {
  const TargetSheet({super.key, this.plan});

  final TargetPlan? plan;

  @override
  State<TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<TargetSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _cgpa = TextEditingController(text: widget.plan?.cgpa.toString());
  late final _units = TextEditingController(
    text: widget.plan?.unitsLeft.toString(),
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
      TargetResult(
        TargetPlan(
          cgpa: Validators.parseNumber(_cgpa.text)!,
          unitsLeft: int.parse(_units.text.trim()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormSheet(
      formKey: _formKey,
      title: 'Target CGPA',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('target-cgpa'),
                controller: _cgpa,
                autofocus: true,
                validator: Validators.previousCgpa,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Target'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: const Key('target-units'),
                controller: _units,
                validator: Validators.previousUnits,
                keyboardType: TextInputType.number,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(labelText: 'Units left'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Set target')),
        if (widget.plan != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const TargetResult(null)),
            child: const Text('Remove'),
          ),
      ],
    );
  }
}
