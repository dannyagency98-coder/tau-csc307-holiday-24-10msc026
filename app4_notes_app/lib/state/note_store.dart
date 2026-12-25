import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../models/note_filter.dart';
import '../services/note_storage.dart';

class NoteStore extends ChangeNotifier {
  NoteStore(this._storage);

  final NoteStorage _storage;
  final List<Note> _notes = [];
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  bool get isEmpty => _notes.isEmpty;

  int count(NoteFilter filter) => _notes.where(filter.matches).length;

  List<Note> search({String query = '', NoteFilter filter = NoteFilter.all}) {
    final results = _notes
        .where((note) => filter.matches(note) && note.contains(query))
        .toList();
    if (filter == NoteFilter.due) {
      results.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    }
    return results;
  }

  int countDueBy(DateTime day) {
    return _notes
        .where(NoteFilter.due.matches)
        .where((note) => !note.dueDate!.isAfter(day))
        .length;
  }

  Future<void> load() async {
    _notes.addAll(await _storage.load());
    _sort();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> save(Note note) {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index == -1) {
      _notes.add(note);
    } else {
      _notes[index] = note;
    }
    return _commit();
  }

  Future<void> delete(Note note) {
    _notes.removeWhere((item) => item.id == note.id);
    return _commit();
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

  void _sort() {
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }
}
