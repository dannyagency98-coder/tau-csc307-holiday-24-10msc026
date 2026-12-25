import 'package:app4_notes_app/models/checklist_item.dart';
import 'package:app4_notes_app/models/note.dart';
import 'package:app4_notes_app/models/note_color.dart';
import 'package:app4_notes_app/models/note_filter.dart';
import 'package:app4_notes_app/services/note_storage.dart';
import 'package:app4_notes_app/state/note_store.dart';
import 'package:app4_notes_app/utils/due_date.dart';
import 'package:app4_notes_app/utils/timestamp.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Note note(String id, String title, String body, int day) {
  final time = DateTime(2026, 12, day, 9);
  return Note(
    id: id,
    title: title,
    body: body,
    createdAt: time,
    updatedAt: time,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final reading = note('1', 'Reading list', 'Clean Code', 20);
  final shopping = note('2', 'Shopping', 'Rice and tomatoes', 21);
  late NoteStore store;

  List<String> titles(List<Note> notes) {
    return notes.map((note) => note.title).toList();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = NoteStore(NoteStorage());
    await store.load();
    await store.save(reading);
    await store.save(shopping);
  });

  test('note survives a JSON round trip', () {
    final original = reading.copyWith(
      isPinned: true,
      isDone: true,
      color: NoteColor.mint,
    );
    expect(Note.fromJson(original.toJson()).toJson(), original.toJson());
  });

  test('ticks a checklist item and finds notes by item', () async {
    await store.save(
      reading.copyWith(checklist: const [ChecklistItem(text: 'Refactoring')]),
    );
    await store.toggleItem(reading, 0);
    final found = store.search(query: 'refactor').single;
    expect(found.checklist.single.isDone, isTrue);

    final reopened = NoteStore(NoteStorage());
    await reopened.load();
    final saved = reopened.search(query: 'refactor').single;
    expect(saved.checklist.single.isDone, isTrue);
  });

  test('lists due notes with the earliest first', () async {
    final today = DateTime(2026, 12, 25);
    await store.save(reading.copyWith(dueDate: () => DateTime(2027, 1, 6)));
    await store.save(shopping.copyWith(dueDate: () => today));
    expect(titles(store.search(filter: NoteFilter.due)), [
      'Shopping',
      'Reading list',
    ]);
    expect(store.countDueBy(today), 1);

    await store.toggleDone(shopping);
    expect(store.countDueBy(today), 0);
  });

  test('describes due dates', () {
    final now = DateTime(2026, 12, 25, 14);
    expect(formatDueDate(DateTime(2026, 12, 24), now: now), 'Overdue, 24 Dec');
    expect(formatDueDate(DateTime(2026, 12, 25), now: now), 'Due today');
    expect(formatDueDate(DateTime(2026, 12, 26), now: now), 'Due tomorrow');
    expect(formatDueDate(DateTime(2027, 1, 6), now: now), 'Due Wed 6 Jan');
    expect(formatDueDate(DateTime(2029, 1, 6), now: now), 'Due Sat 6 Jan 2029');

    String badge(DateTime date, {bool isDone = false}) =>
        formatDueBadge(date, isDone: isDone, now: now);
    expect(badge(DateTime(2026, 12, 24)), 'Overdue');
    expect(badge(DateTime(2026, 12, 24), isDone: true), 'Due 24 Dec');
    expect(badge(DateTime(2026, 12, 25)), 'Due today');
  });

  test('older notes without a colour use the default', () {
    final json = reading.toJson()..remove('color');
    expect(Note.fromJson(json).color, NoteColor.butter);
  });

  test('keeps notes after a restart', () async {
    await store.togglePinned(reading);
    await store.toggleDone(shopping);

    final restarted = NoteStore(NoteStorage());
    await restarted.load();
    expect(titles(restarted.search()), ['Reading list', 'Shopping']);
    expect(restarted.search().first.isPinned, isTrue);
    expect(restarted.count(NoteFilter.done), 1);
  });

  test('updates and deletes notes', () async {
    await store.save(reading.copyWith(title: 'Books'));
    expect(titles(store.search()), ['Shopping', 'Books']);

    await store.delete(shopping);
    expect(titles(store.search()), ['Books']);
  });

  test('searches title and body without case sensitivity', () {
    expect(titles(store.search(query: 'READING')), ['Reading list']);
    expect(titles(store.search(query: 'tomato')), ['Shopping']);
    expect(store.search(query: 'missing'), isEmpty);
  });

  test('starts empty when stored data is damaged', () async {
    SharedPreferences.setMockInitialValues({'notes': 'not json'});
    final damaged = NoteStore(NoteStorage());
    await damaged.load();
    expect(damaged.isEmpty, isTrue);
  });

  test('formats timestamps relative to today', () {
    final now = DateTime(2026, 12, 25, 18);
    expect(
      formatTimestamp(DateTime(2026, 12, 25, 9, 5), now: now),
      'Today, 9:05 AM',
    );
    expect(
      formatTimestamp(DateTime(2026, 12, 24, 21), now: now),
      'Yesterday, 9:00 PM',
    );
    expect(
      formatTimestamp(DateTime(2025, 1, 2, 12), now: now),
      '2 Jan 2025, 12:00 PM',
    );
    String short(DateTime time) => formatShortTimestamp(time, now: now);
    expect(short(DateTime(2026, 12, 25, 9, 5)), '9:05 AM');
    expect(short(DateTime(2026, 12, 24, 21)), 'Yesterday');
    expect(short(DateTime(2025, 1, 2, 12)), '2 Jan 2025');
  });
}
