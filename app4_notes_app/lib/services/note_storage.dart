import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/deleted_note.dart';
import '../models/note.dart';
import '../models/note_layout.dart';
import '../models/note_order.dart';

class NoteStorage {
  static const _notesKey = 'notes';
  static const _deletedKey = 'deletedNotes';
  static const _layoutKey = 'noteLayout';
  static const _orderKey = 'noteOrder';

  static const keys = [_notesKey, _deletedKey, _layoutKey, _orderKey];

  Future<List<Note>> load() => _loadList(_notesKey, Note.fromJson);

  Future<void> save(List<Note> notes) {
    return _saveString(
      _notesKey,
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
  }

  Future<List<DeletedNote>> loadDeleted() {
    return _loadList(_deletedKey, DeletedNote.fromJson);
  }

  Future<void> saveDeleted(List<DeletedNote> notes) {
    return _saveString(
      _deletedKey,
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
  }

  Future<NoteLayout> loadLayout() async {
    final preferences = await SharedPreferences.getInstance();
    return NoteLayout.fromName(preferences.getString(_layoutKey));
  }

  Future<void> saveLayout(NoteLayout layout) {
    return _saveString(_layoutKey, layout.name);
  }

  Future<NoteOrder> loadOrder() async {
    final preferences = await SharedPreferences.getInstance();
    return NoteOrder.fromName(preferences.getString(_orderKey));
  }

  Future<void> saveOrder(NoteOrder order) => _saveString(_orderKey, order.name);

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(key);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> _saveString(String key, String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, value);
  }
}
