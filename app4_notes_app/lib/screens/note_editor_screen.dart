import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';
import '../models/note.dart';
import '../models/note_color.dart';
import '../theme/app_theme.dart';
import '../utils/timestamp.dart';
import '../widgets/checklist_editor.dart';
import '../widgets/color_picker.dart';
import '../widgets/due_date_button.dart';

class NoteEditorResult {
  const NoteEditorResult.saved(this.note) : isDeleted = false;

  const NoteEditorResult.deleted(this.note) : isDeleted = true;

  final Note note;
  final bool isDeleted;
}

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.note?.title);
  late final _bodyController = TextEditingController(text: widget.note?.body);
  late final _checklist = [
    for (final item in widget.note?.checklist ?? const <ChecklistItem>[])
      ChecklistDraft(item: item),
  ];
  late var _color = widget.note?.color ?? NoteColor.butter;
  late var _dueDate = widget.note?.dueDate;
  late var _isPinned = widget.note?.isPinned ?? false;

  List<ChecklistItem> get _items {
    return _checklist
        .map((draft) => draft.toItem())
        .where((item) => item.text.isNotEmpty)
        .toList();
  }

  bool get _checklistChanged {
    final original = widget.note?.checklist ?? const [];
    final current = _items;
    if (original.length != current.length) return true;
    for (var i = 0; i < current.length; i++) {
      if (original[i].text != current[i].text ||
          original[i].isDone != current[i].isDone) {
        return true;
      }
    }
    return false;
  }

  bool get _hasChanges {
    return _titleController.text != (widget.note?.title ?? '') ||
        _bodyController.text != (widget.note?.body ?? '') ||
        _checklistChanged ||
        _dueDate != widget.note?.dueDate ||
        _color != (widget.note?.color ?? NoteColor.butter) ||
        _isPinned != (widget.note?.isPinned ?? false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    for (final draft in _checklist) {
      draft.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    final draft = ChecklistDraft();
    setState(() => _checklist.add(draft));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) draft.focusNode.requestFocus();
    });
  }

  void _removeItem(ChecklistDraft draft) {
    setState(() => _checklist.remove(draft));
    WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final note =
        widget.note?.copyWith(
          title: title,
          body: body,
          color: _color,
          checklist: _items,
          dueDate: () => _dueDate,
          isPinned: _isPinned,
          updatedAt: DateTime.now(),
        ) ??
        Note.create(
          title: title,
          body: body,
          color: _color,
          checklist: _items,
          dueDate: _dueDate,
          isPinned: _isPinned,
        );
    Navigator.pop(context, NoteEditorResult.saved(note));
  }

  void _delete(Note note) {
    Navigator.pop(context, NoteEditorResult.deleted(note));
  }

  Future<void> _confirmDiscard() async {
    FocusScope.of(context).unfocus();
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this note have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
        ],
      ),
    );
    if (shouldDiscard == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<NoteEditorResult>(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Theme(
        data: AppTheme.light,
        child: Scaffold(
          backgroundColor: _color.paper,
          appBar: _buildAppBar(),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  children: [
                    Expanded(child: _buildPage()),
                    _buildToolbar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    final note = widget.note;
    return AppBar(
      backgroundColor: _color.paper,
      foregroundColor: AppColors.ink,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      actions: [
        IconButton(
          tooltip: _isPinned ? 'Unpin' : 'Pin',
          onPressed: () => setState(() => _isPinned = !_isPinned),
          icon: Icon(
            _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          ),
        ),
        if (note != null)
          IconButton(
            tooltip: 'Delete note',
            onPressed: () => _delete(note),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildPage() {
    final note = widget.note;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              note == null
                  ? 'New note'
                  : 'Created ${formatTimestamp(note.createdAt)}',
              style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 4),
            TextFormField(
              key: const Key('title-input'),
              controller: _titleController,
              autofocus: note == null,
              onChanged: (_) => setState(() {}),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a title'
                  : null,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: AppColors.ink,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 36,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
              decoration: _plainDecoration('Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('body-input'),
              controller: _bodyController,
              onChanged: (_) => setState(() {}),
              minLines: 2,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: AppColors.ink,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                height: 1.5,
              ),
              decoration: _plainDecoration('Start writing'),
            ),
            const SizedBox(height: 12),
            ChecklistEditor(
              drafts: _checklist,
              onChanged: () => setState(() {}),
              onAdd: _addItem,
              onRemove: _removeItem,
            ),
            const SizedBox(height: 20),
            DueDateButton(
              dueDate: _dueDate,
              onChanged: (date) => setState(() => _dueDate = date),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _plainDecoration(String hint) {
    return InputDecoration(
      filled: false,
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.inkSoft),
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: ColorPicker(
              selected: _color,
              onSelected: (color) => setState(() => _color = color),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
            ),
            onPressed: _save,
            child: const Text('Save note'),
          ),
        ],
      ),
    );
  }
}
