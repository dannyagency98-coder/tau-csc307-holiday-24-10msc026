import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../models/note_filter.dart';
import '../models/note_label.dart';
import '../models/note_layout.dart';
import '../state/note_store.dart';
import '../state/settings_store.dart';
import '../theme/app_theme.dart';
import '../utils/due_date.dart';
import '../widgets/add_button.dart';
import '../widgets/label_button.dart';
import '../widgets/note_card.dart';
import '../widgets/note_filter_bar.dart';
import '../widgets/note_row.dart';
import '../widgets/note_search_field.dart';
import '../widgets/note_wall.dart';
import '../widgets/notes_toolbar.dart';
import '../widgets/planner_header.dart';
import '../widgets/selectable_note.dart';
import '../widgets/selection_bar.dart';
import 'note_actions.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.settings});

  final NoteStore store;
  final SettingsStore settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 680.0;

  final _searchController = TextEditingController();
  var _filter = NoteFilter.all;
  NoteLabel? _selectedLabel;
  final _selectedIds = <String>{};
  var _isSelecting = false;
  var _isScrolled = false;

  NoteStore get _store => widget.store;

  NoteLabel? get _label {
    return _store.labels.contains(_selectedLabel) ? _selectedLabel : null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Note? note]) async {
    final saved = await openNote(context, _store, note: note);
    if (saved != null && mounted) _showNote(saved);
  }

  void _showNote(Note note) {
    final hasLabel = _label == null || note.label == _label;
    if (_filter.matches(note) &&
        note.contains(_searchController.text) &&
        hasLabel) {
      return;
    }
    setState(() {
      _filter = NoteFilter.all;
      _selectedLabel = null;
      _searchController.clear();
    });
  }

  List<Note> get _selectedNotes {
    return _store
        .search()
        .where((note) => _selectedIds.contains(note.id))
        .toList();
  }

  void _startSelecting() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _isSelecting = true);
  }

  void _select(Note note) {
    if (!_isSelecting) _startSelecting();
    setState(() {
      if (!_selectedIds.remove(note.id)) _selectedIds.add(note.id);
    });
  }

  void _stopSelecting() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
    });
  }

  void _pinSelected(List<Note> notes, bool isPinned) {
    _store.saveAll([
      for (final note in notes) note.copyWith(isPinned: isPinned),
    ]);
    _stopSelecting();
  }

  Future<void> _labelSelected(List<Note> notes) async {
    final label = await pickLabel(context);
    if (label == null || !mounted) return;
    _stopSelecting();
    await _store.saveAll([
      for (final note in notes) note.copyWith(label: () => label),
    ]);
  }

  void _archiveSelected(List<Note> notes) {
    setArchived(context, _store, notes, isArchived: true);
    _stopSelecting();
  }

  void _deleteSelected(List<Note> notes) {
    deleteNotes(context, _store, notes);
    _stopSelecting();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical) {
      final isScrolled = notification.metrics.pixels > 40;
      if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    }
    return false;
  }

  void _openSettings() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SettingsScreen(store: _store, settings: widget.settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSelecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSelecting) _stopSelecting();
      },
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          floatingActionButton: _isSelecting
              ? null
              : AddButton(
                  icon: Icons.edit_rounded,
                  label: 'New note',
                  isExtended: !_isScrolled,
                  onPressed: _openEditor,
                ),
          bottomNavigationBar: _isSelecting ? _buildSelectionBar() : null,
          body: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ListenableBuilder(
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
        ),
      ),
    );
  }

  Widget _buildSelectionBar() {
    final notes = _selectedNotes;
    final arePinned = notes.isNotEmpty && notes.every((note) => note.isPinned);
    return SelectionBar(
      count: notes.length,
      arePinned: arePinned,
      onPinned: () => _pinSelected(notes, !arePinned),
      onLabelled: () => _labelSelected(notes),
      onArchived: () => _archiveSelected(notes),
      onDeleted: () => _deleteSelected(notes),
      onClosed: _stopSelecting,
    );
  }

  Widget _buildNarrow() {
    return ColoredBox(
      color: AppColors.marigold,
      child: SafeArea(
        bottom: false,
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
      onOpenSettings: _openSettings,
      searchField: NoteSearchField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildNotes() {
    final notes = _store.search(
      query: _searchController.text,
      filter: _filter,
      label: _label,
    );

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: MediaQuery.sizeOf(context).height / 2,
      ),
      padding: const EdgeInsets.only(top: 16, bottom: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_store.isEmpty) ...[
            NoteFilterBar(
              store: _store,
              filter: _filter,
              label: _label,
              onFilterChanged: (filter) => setState(() => _filter = filter),
              onLabelChanged: (label) {
                setState(() => _selectedLabel = label);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: NotesToolbar(
                order: _store.order,
                layout: _store.layout,
                onOrderChanged: _store.setOrder,
                onLayoutChanged: _store.setLayout,
                onSelect: _startSelecting,
              ),
            ),
          ],
          if (notes.isEmpty)
            _EmptyMessage(hasNotes: !_store.isEmpty)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _store.layout == NoteLayout.boxes
                  ? NoteWall(notes: notes, cardBuilder: _buildCard)
                  : _buildList(notes),
            ),
        ],
      ),
    );
  }

  Widget _buildList(List<Note> notes) {
    return Column(
      spacing: 10,
      children: [
        for (final note in notes)
          KeyedSubtree(
            key: ValueKey(note.id),
            child: _buildSelectable(
              note,
              NoteRow(
                note: note,
                onTap: () => _openEditor(note),
                onToggleDone: () => toggleDone(context, _store, note),
                onTogglePinned: () => _store.togglePinned(note),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCard(Note note) {
    return _buildSelectable(
      note,
      NoteCard(
        note: note,
        onTap: () => _openEditor(note),
        onToggleDone: () => toggleDone(context, _store, note),
        onTogglePinned: () => _store.togglePinned(note),
        onToggleItem: (index) => _store.toggleItem(note, index),
      ),
    );
  }

  Widget _buildSelectable(Note note, Widget child) {
    return SelectableNote(
      title: note.title,
      isSelecting: _isSelecting,
      isSelected: _selectedIds.contains(note.id),
      onSelected: () => _select(note),
      child: child,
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
