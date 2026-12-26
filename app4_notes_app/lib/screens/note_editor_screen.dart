import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';
import '../models/note.dart';
import '../models/note_color.dart';
import '../models/note_template.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../utils/note_format.dart';
import '../utils/note_text.dart';
import '../utils/timestamp.dart';
import '../widgets/checklist_editor.dart';
import '../widgets/color_picker.dart';
import '../widgets/due_date_button.dart';
import '../widgets/format_bar.dart';
import '../widgets/label_button.dart';
import '../widgets/repeat_button.dart';
import '../widgets/template_picker.dart';

class NoteEditorResult {
  const NoteEditorResult.saved(this.note) : isDeleted = false;

  const NoteEditorResult.deleted(this.note) : isDeleted = true;

  final Note note;
  final bool isDeleted;
}

enum _NoteAction { share, copy, archive, delete }

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note, this.dueDate});

  final Note? note;
  final DateTime? dueDate;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  static const _titleLimit = 80;

  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.note?.title);
  late final _bodyController = NoteTextController(text: widget.note?.body);
  final _bodyFocus = FocusNode();
  final _bodyHistory = UndoHistoryController();
  late final _checklist = [
    for (final item in widget.note?.checklist ?? const <ChecklistItem>[])
      ChecklistDraft(item: item),
  ];
  late var _color = widget.note?.color ?? NoteColor.butter;
  late final _firstDueDate = widget.note?.dueDate ?? widget.dueDate;
  late var _dueDate = _firstDueDate;
  late var _label = widget.note?.label;
  late var _repeat = widget.note?.repeat;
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

  bool get _isBlank {
    return widget.note == null &&
        _titleController.text.isEmpty &&
        _bodyController.text.isEmpty &&
        _checklist.isEmpty;
  }

  bool get _hasChanges {
    return _titleController.text != (widget.note?.title ?? '') ||
        _bodyController.text != (widget.note?.body ?? '') ||
        _checklistChanged ||
        _dueDate != _firstDueDate ||
        _label != widget.note?.label ||
        _repeat != widget.note?.repeat ||
        _color != (widget.note?.color ?? NoteColor.butter) ||
        _isPinned != (widget.note?.isPinned ?? false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    _bodyHistory.dispose();
    for (final draft in _checklist) {
      draft.dispose();
    }
    super.dispose();
  }

  void _useTemplate(NoteTemplate template) {
    setState(() {
      _titleController.text = template.title;
      _bodyController.text = template.body;
      _checklist.addAll([
        for (final text in template.items)
          ChecklistDraft(item: ChecklistItem(text: text)),
      ]);
      _color = template.color;
      _label = template.label;
    });
  }

  void _setDueDate(DateTime? date) {
    setState(() {
      _dueDate = date;
      if (date == null) _repeat = null;
    });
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

  void _save({bool? isArchived}) {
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
          label: () => _label,
          isPinned: _isPinned,
          isArchived: isArchived,
          repeat: () => _repeat,
          updatedAt: DateTime.now(),
        ) ??
        Note.create(
          title: title,
          body: body,
          color: _color,
          checklist: _items,
          dueDate: _dueDate,
          label: _label,
          isPinned: _isPinned,
          repeat: _repeat,
        );
    Navigator.pop(context, NoteEditorResult.saved(note));
  }

  void _copy() {
    if (!_formKey.currentState!.validate()) return;
    final note = Note.create(
      title: _copyTitle,
      body: _bodyController.text.trim(),
      color: _color,
      checklist: _items,
      dueDate: _dueDate,
      label: _label,
      repeat: _repeat,
    );
    Navigator.pop(context, NoteEditorResult.saved(note));
  }

  String get _copyTitle {
    const suffix = ' copy';
    final title = _titleController.text.trim().characters;
    return '${title.take(_titleLimit - suffix.length)}$suffix';
  }

  void _share(BuildContext context) {
    ShareService.text(
      context,
      noteAsText(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        checklist: _items,
      ),
    );
  }

  void _runAction(BuildContext context, _NoteAction action, Note note) {
    switch (action) {
      case _NoteAction.share:
        _share(context);
      case _NoteAction.copy:
        _copy();
      case _NoteAction.archive:
        _save(isArchived: !note.isArchived);
      case _NoteAction.delete:
        _delete(note);
    }
  }

  String _describe(_NoteAction action, Note note) => switch (action) {
    _NoteAction.share => 'Share',
    _NoteAction.copy => 'Make a copy',
    _NoteAction.archive => note.isArchived ? 'Move back' : 'Archive',
    _NoteAction.delete => 'Delete',
  };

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
          Builder(
            builder: (context) => PopupMenuButton<_NoteAction>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (action) => _runAction(context, action, note),
              itemBuilder: (_) => [
                for (final action in _NoteAction.values)
                  PopupMenuItem(
                    value: action,
                    child: Text(_describe(action, note)),
                  ),
              ],
            ),
          ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(72, 40),
            backgroundColor: AppColors.ink,
            foregroundColor: Colors.white,
          ),
          onPressed: () => _save(),
          child: const Text('Save'),
        ),
        const SizedBox(width: 20),
      ],
    );
  }

  Widget _buildPage() {
    final note = widget.note;
    final words = countWords(_bodyController.text);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                note == null
                    ? 'New note'
                    : 'Created ${formatTimestamp(note.createdAt)}',
                if (words > 0) formatWordCount(words),
              ].join(', '),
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
              inputFormatters: [LengthLimitingTextInputFormatter(_titleLimit)],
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
              focusNode: _bodyFocus,
              undoController: _bodyHistory,
              inputFormatters: [BulletFormatter()],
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
            const SizedBox(height: 20),
            ChecklistEditor(
              drafts: _checklist,
              onChanged: () => setState(() {}),
              onAdd: _addItem,
              onRemove: _removeItem,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DueDateButton(dueDate: _dueDate, onChanged: _setDueDate),
                if (_dueDate != null)
                  RepeatButton(
                    repeat: _repeat,
                    onChanged: (repeat) => setState(() => _repeat = repeat),
                  ),
                LabelButton(
                  label: _label,
                  onChanged: (label) => setState(() => _label = label),
                ),
              ],
            ),
            if (_isBlank) ...[
              const SizedBox(height: 28),
              TemplatePicker(onSelected: _useTemplate),
            ],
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
      child: TextFieldTapRegion(
        child: ListenableBuilder(
          listenable: _bodyFocus,
          builder: (context, _) => _bodyFocus.hasFocus
              ? FormatBar(
                  controller: _bodyController,
                  history: _bodyHistory,
                  onChanged: () => setState(() {}),
                  onClosed: _bodyFocus.unfocus,
                )
              : ColorPicker(
                  selected: _color,
                  onSelected: (color) => setState(() => _color = color),
                ),
        ),
      ),
    );
  }
}
