import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../utils/timestamp.dart';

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
  late var _isPinned = widget.note?.isPinned ?? false;

  bool get _hasChanges {
    return _titleController.text != (widget.note?.title ?? '') ||
        _bodyController.text != (widget.note?.body ?? '') ||
        _isPinned != (widget.note?.isPinned ?? false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final note =
        widget.note?.copyWith(
          title: title,
          body: body,
          isPinned: _isPinned,
          updatedAt: DateTime.now(),
        ) ??
        Note.create(title: title, body: body, isPinned: _isPinned);
    Navigator.pop(context, NoteEditorResult.saved(note));
  }

  void _delete(Note note) {
    Navigator.pop(context, NoteEditorResult.deleted(note));
  }

  Future<void> _confirmDiscard() async {
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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
    final note = widget.note;
    final scheme = Theme.of(context).colorScheme;

    return PopScope<NoteEditorResult>(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(note == null ? 'New note' : 'Edit note'),
          actions: [
            IconButton(
              tooltip: _isPinned ? 'Unpin' : 'Pin',
              onPressed: () => setState(() => _isPinned = !_isPinned),
              icon: Icon(
                _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: _isPinned ? scheme.primary : null,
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
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('title-input'),
                        controller: _titleController,
                        autofocus: note == null,
                        onChanged: (_) => setState(() {}),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a title'
                            : null,
                        maxLength: 80,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('body-input'),
                        controller: _bodyController,
                        onChanged: (_) => setState(() {}),
                        minLines: 8,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                        decoration: const InputDecoration(
                          labelText: 'Note',
                          alignLabelWithHint: true,
                        ),
                      ),
                      if (note != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Created ${formatTimestamp(note.createdAt)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _save,
                        child: const Text('Save note'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
