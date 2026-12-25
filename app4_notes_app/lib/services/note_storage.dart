import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NoteStorage {
  static const _notesKey = 'notes';

  Future<List<Note>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_notesKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => Note.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(List<Note> notes) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _notesKey,
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
  }
}
