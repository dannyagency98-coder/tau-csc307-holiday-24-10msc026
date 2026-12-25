import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../models/note_filter.dart';
import '../state/note_store.dart';
import '../theme/app_theme.dart';
import '../utils/due_date.dart';
import '../widgets/note_card.dart';
import '../widgets/note_search_field.dart';
import '../widgets/note_wall.dart';
import '../widgets/planner_header.dart';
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

  late final AppLifecycleListener _lifecycle;

  NoteStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
      _showNote(result.note);
      await _store.save(result.note);
    }
  }

  void _showNote(Note note) {
    if (_filter.matches(note) && note.contains(_searchController.text)) return;
    setState(() {
      _filter = NoteFilter.all;
      _searchController.clear();
    });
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
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        bottomNavigationBar: _AddBar(onPressed: _openEditor),
        body: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            if (_store.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                return constraints.maxWidth >= _wideBreakpoint
                    ? _buildWide()
                    : _buildNarrow();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildNarrow() {
    return ColoredBox(
      color: AppColors.marigold,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            _buildHeader(),
            ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: _buildNotes(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWide() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: ColoredBox(
            color: AppColors.marigold,
            child: SingleChildScrollView(child: _buildHeader()),
          ),
        ),
        Expanded(
          flex: 3,
          child: SafeArea(
            left: false,
            bottom: false,
            child: SingleChildScrollView(child: _buildNotes()),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return PlannerHeader(
      done: _store.count(NoteFilter.done),
      total: _store.count(NoteFilter.all),
      dueCount: _store.countDueBy(dateOnly(DateTime.now())),
      searchField: NoteSearchField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildNotes() {
    final notes = _store.search(query: _searchController.text, filter: _filter);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: MediaQuery.sizeOf(context).height / 2,
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_store.isEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 20, right: 12, bottom: 16),
              child: Row(
                children: [
                  for (final filter in NoteFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text('${filter.label} ${_store.count(filter)}'),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    ),
                ],
              ),
            ),
          if (notes.isEmpty)
            _EmptyMessage(hasNotes: !_store.isEmpty)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: NoteWall(notes: notes, cardBuilder: _buildCard),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(Note note) {
    return NoteCard(
      note: note,
      onTap: () => _openEditor(note),
      onToggleDone: () => _store.toggleDone(note),
      onTogglePinned: () => _store.togglePinned(note),
      onToggleItem: (index) => _store.toggleItem(note, index),
    );
  }
}

class _AddBar extends StatelessWidget {
  const _AddBar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onPressed,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('New note'),
                ),
              ),
            ),
          ),
        ),
      ),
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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasNotes ? 'No matching notes' : 'No notes yet',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            hasNotes
                ? 'Try another word or filter.'
                : 'Write your first note. It stays on this device.',
            style: TextStyle(fontSize: 17, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
