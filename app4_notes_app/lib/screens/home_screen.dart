import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../models/note_filter.dart';
import '../state/note_store.dart';
import '../widgets/note_card.dart';
import '../widgets/note_search_field.dart';
import '../widgets/progress_card.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final NoteStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 760.0;

  final _searchController = TextEditingController();
  var _filter = NoteFilter.all;

  NoteStore get _store => widget.store;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Note? note]) async {
    final result = await Navigator.push<NoteEditorResult>(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );
    if (result == null || !mounted) return;
    if (result.isDeleted) {
      await _delete(result.note);
    } else {
      await _store.save(result.note);
    }
  }

  Future<void> _delete(Note note) async {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text('${note.title} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.save(note),
          ),
        ),
      );
    await _store.delete(note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: const Text('Notes and tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                if (_store.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return LayoutBuilder(
                  builder: (context, constraints) => _buildNotes(
                    columns: constraints.maxWidth >= _wideBreakpoint ? 2 : 1,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotes({required int columns}) {
    final notes = _store.search(query: _searchController.text, filter: _filter);
    final rowCount = (notes.length / columns).ceil();

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
      itemCount: notes.isEmpty ? 2 : rowCount + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildHeader();
        if (notes.isEmpty) return _EmptyMessage(hasNotes: !_store.isEmpty);

        final start = (index - 1) * columns;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) const SizedBox(width: 12),
                Expanded(
                  child: start + column < notes.length
                      ? _buildCard(notes[start + column])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_store.isEmpty) ...[
          ProgressCard(
            done: _store.count(NoteFilter.done),
            total: _store.count(NoteFilter.all),
          ),
          const SizedBox(height: 24),
        ],
        NoteSearchField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in NoteFilter.values)
              ChoiceChip(
                showCheckmark: false,
                label: Text('${filter.label} ${_store.count(filter)}'),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCard(Note note) {
    return NoteCard(
      key: ValueKey(note.id),
      note: note,
      onTap: () => _openEditor(note),
      onToggleDone: () => _store.toggleDone(note),
      onTogglePinned: () => _store.togglePinned(note),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.hasNotes});

  final bool hasNotes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Icon(
            hasNotes ? Icons.search_off_rounded : Icons.edit_note_rounded,
            size: 44,
            color: scheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            hasNotes ? 'No matching notes' : 'No notes yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            hasNotes
                ? 'Try another word or filter.'
                : 'Write your first note. It stays on this device.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
