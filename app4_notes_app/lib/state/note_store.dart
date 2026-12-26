import 'package:flutter/foundation.dart';

import '../models/deleted_note.dart';
import '../models/note.dart';
import '../models/note_filter.dart';
import '../models/note_label.dart';
import '../models/note_layout.dart';
import '../models/note_order.dart';
import '../services/note_storage.dart';

class NoteStore extends ChangeNotifier {
  NoteStore(this._storage);

  final NoteStorage _storage;
  final List<Note> _notes = [];
  final List<DeletedNote> _deleted = [];
  var _layout = NoteLayout.boxes;
  var _order = NoteOrder.edited;
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  Iterable<Note> get _active => _notes.where((note) => !note.isArchived);

  bool get isEmpty => _active.isEmpty;

  List<Note> get archived => _notes.where((note) => note.isArchived).toList();

  NoteLayout get layout => _layout;

  NoteOrder get order => _order;

  List<DeletedNote> get deleted => List.unmodifiable(_deleted);

  List<NoteLabel> get labels {
    return NoteLabel.values.where((label) => countLabel(label) > 0).toList();
  }

  int countLabel(NoteLabel label) {
    return _active.where((note) => note.label == label).length;
  }

  int count(NoteFilter filter) => _active.where(filter.matches).length;

  List<Note> search({
    String query = '',
    NoteFilter filter = NoteFilter.all,
    NoteLabel? label,
  }) {
    final results = _active
        .where((note) => filter.matches(note) && note.contains(query))
        .where((note) => label == null || note.label == label)
        .toList();
    if (filter == NoteFilter.due) {
      results.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    }
    return results;
  }

  List<Note> dueOn(DateTime day) {
    return _active.where((note) => note.dueDate == day).toList();
  }

  int countDueBy(DateTime day) {
    return _active
        .where(NoteFilter.due.matches)
        .where((note) => !note.dueDate!.isAfter(day))
        .length;
  }

  Future<void> load() async {
    final notes = await _storage.load();
    final deleted = await _storage.loadDeleted();
    final now = DateTime.now();
    _notes
      ..clear()
      ..addAll(notes);
    _deleted
      ..clear()
      ..addAll(deleted.where((item) => item.daysLeft(now) > 0));
    _layout = await _storage.loadLayout();
    _order = await _storage.loadOrder();
    _sort();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> save(Note note) => saveAll([note]);

  Future<void> saveAll(List<Note> notes) {
    for (final note in notes) {
      final index = _notes.indexWhere((item) => item.id == note.id);
      if (index == -1) {
        _notes.add(note);
      } else {
        _notes[index] = note;
      }
    }
    return _commit();
  }

  Future<void> delete(Note note) => deleteAll([note]);

  Future<void> deleteAll(List<Note> notes) async {
    final ids = notes.map((note) => note.id).toSet();
    final now = DateTime.now();
    _notes.removeWhere((item) => ids.contains(item.id));
    _deleted.insertAll(0, [
      for (final note in notes) DeletedNote(note: note, deletedAt: now),
    ]);
    await _commit();
    await _storage.saveDeleted(_deleted);
  }

  Future<void> restore(Note note) => restoreAll([note]);

  Future<void> restoreAll(List<Note> notes) async {
    final ids = notes.map((note) => note.id).toSet();
    _deleted.removeWhere((item) => ids.contains(item.note.id));
    await saveAll(notes);
    await _storage.saveDeleted(_deleted);
  }

  Future<void> deleteForever(Note note) {
    _deleted.removeWhere((item) => item.note.id == note.id);
    return _commitDeleted();
  }

  Future<void> emptyDeleted() {
    _deleted.clear();
    return _commitDeleted();
  }

  Future<void> setLayout(NoteLayout layout) async {
    _layout = layout;
    notifyListeners();
    await _storage.saveLayout(layout);
  }

  Future<void> setOrder(NoteOrder order) async {
    _order = order;
    _sort();
    notifyListeners();
    await _storage.saveOrder(order);
  }

  Future<void> togglePinned(Note note) {
    return _update(
      note.id,
      (current) => current.copyWith(isPinned: !current.isPinned),
    );
  }

  Future<void> toggleDone(Note note) {
    return _update(
      note.id,
      (current) => current.copyWith(isDone: !current.isDone),
    );
  }

  Future<void> toggleItem(Note note, int index) {
    return _update(note.id, (current) => current.withItemToggled(index));
  }

  Future<void> _update(String id, Note Function(Note current) change) async {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes[index] = change(_notes[index]);
    await _commit();
  }

  Future<void> _commit() async {
    _sort();
    notifyListeners();
    await _storage.save(_notes);
  }

  Future<void> _commitDeleted() async {
    notifyListeners();
    await _storage.saveDeleted(_deleted);
  }

  void _sort() {
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return _order.compare(a, b);
    });
  }
}
