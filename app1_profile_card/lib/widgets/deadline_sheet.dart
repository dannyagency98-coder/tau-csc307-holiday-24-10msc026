import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/deadline.dart';
import '../utils/deadline_format.dart';
import '../utils/validators.dart';
import 'form_sheet.dart';

class DeadlineSheet extends StatefulWidget {
  const DeadlineSheet({super.key, this.deadline});

  final Deadline? deadline;

  @override
  State<DeadlineSheet> createState() => _DeadlineSheetState();
}

class _DeadlineSheetState extends State<DeadlineSheet> {
  final _formKey = GlobalKey<FormState>();
  final _today = DateUtils.dateOnly(DateTime.now());
  late final _title = TextEditingController(text: widget.deadline?.title);
  late final String _id =
      widget.deadline?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
  late var _kind = widget.deadline?.kind ?? DeadlineKind.assignment;
  late var _date = widget.deadline?.date ?? DateUtils.addDaysToDate(_today, 7);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final latest = DateTime(_today.year + 5, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child!,
      ),
      initialDate: _date,
      firstDate: _date.isBefore(_today) ? _date : _today,
      lastDate: _date.isAfter(latest) ? _date : latest,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Deadline(
        id: _id,
        title: _title.text.trim(),
        kind: _kind,
        date: _date,
        isDone: widget.deadline?.isDone ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isNew = widget.deadline == null;
    return FormSheet(
      formKey: _formKey,
      title: isNew ? 'Add a deadline' : 'Edit deadline',
      children: [
        TextFormField(
          key: const Key('deadline-title'),
          controller: _title,
          autofocus: isNew,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(60)],
          decoration: const InputDecoration(labelText: 'What is due?'),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in DeadlineKind.values)
              ChoiceChip(
                showCheckmark: false,
                label: Text(kind.label),
                selected: kind == _kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            onTap: _pickDate,
            leading: Icon(Icons.event_rounded, color: scheme.primary),
            title: Text(
              formatDeadlineDate(context, _date),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _save,
          child: Text(isNew ? 'Add deadline' : 'Save changes'),
        ),
      ],
    );
  }
}
