import 'package:app4_notes_app/models/checklist_item.dart';
import 'package:app4_notes_app/models/deleted_note.dart';
import 'package:app4_notes_app/models/note.dart';
import 'package:app4_notes_app/models/note_color.dart';
import 'package:app4_notes_app/models/note_filter.dart';
import 'package:app4_notes_app/models/note_label.dart';
import 'package:app4_notes_app/models/note_order.dart';
import 'package:app4_notes_app/models/note_repeat.dart';
import 'package:app4_notes_app/services/note_storage.dart';
import 'package:app4_notes_app/state/note_store.dart';
import 'package:app4_notes_app/utils/due_date.dart';
import 'package:app4_notes_app/utils/note_format.dart';
import 'package:app4_notes_app/utils/note_text.dart';
import 'package:app4_notes_app/utils/timestamp.dart';
import 'package:flutter/services.dart';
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
      label: () => NoteLabel.school,
      isArchived: true,
      repeat: () => NoteRepeat.weekly,
    );
    expect(Note.fromJson(original.toJson()).toJson(), original.toJson());
  });

  test('hides archived notes from the wall, counts and calendar', () async {
    final due = DateTime(2026, 12, 30);
    await store.save(
      reading.copyWith(dueDate: () => due, label: () => NoteLabel.school),
    );
    expect(store.dueOn(due), hasLength(1));
    await store.save(
      reading.copyWith(
        dueDate: () => due,
        label: () => NoteLabel.school,
        isArchived: true,
      ),
    );
    expect(titles(store.search()), ['Shopping']);
    expect(store.dueOn(due), isEmpty);
    expect(store.search(label: NoteLabel.school), isEmpty);
    final restarted = NoteStore(NoteStorage());
    await restarted.load();
    expect(titles(restarted.archived), ['Reading list']);
  });

  test('deletes and restores several notes together', () async {
    await store.deleteAll([reading, shopping]);
    expect(store.isEmpty, isTrue);
    expect(store.deleted, hasLength(2));
    await store.restoreAll([reading, shopping]);
    expect(store.search(), hasLength(2));
    expect(store.deleted, isEmpty);
  });

  test('finds the next date of a repeating note', () {
    final today = DateTime(2026, 12, 26);
    DateTime next(NoteRepeat repeat, DateTime due) {
      return repeat.nextAfter(due, today: today);
    }

    expect(next(NoteRepeat.daily, today), DateTime(2026, 12, 27));
    expect(
      next(NoteRepeat.daily, DateTime(2026, 12, 1)),
      DateTime(2026, 12, 27),
    );
    expect(
      next(NoteRepeat.weekly, DateTime(2026, 12, 15)),
      DateTime(2026, 12, 29),
    );
    expect(next(NoteRepeat.weekly, DateTime(2027, 1, 2)), DateTime(2027, 1, 9));
    expect(
      next(NoteRepeat.monthly, DateTime(2026, 11, 30)),
      DateTime(2026, 12, 30),
    );
    expect(
      NoteRepeat.monthly.nextAfter(
        DateTime(2027, 1, 31),
        today: DateTime(2027, 1, 31),
      ),
      DateTime(2027, 2, 28),
    );
  });

  test('unticks the checklist when a repeating note moves on', () {
    final chores = reading.copyWith(
      dueDate: () => DateTime(2026, 12, 26),
      repeat: () => NoteRepeat.weekly,
      checklist: const [ChecklistItem(text: 'Sweep', isDone: true)],
    );
    final next = chores.nextRepeat(today: DateTime(2026, 12, 26))!;
    expect(next.dueDate, DateTime(2027, 1, 2));
    expect(next.checklist.single.isDone, isFalse);
    expect(reading.nextRepeat(today: DateTime(2026, 12, 26)), isNull);
  });

  test('adds and removes formatting marks', () {
    const value = TextEditingValue(
      text: 'one\ntwo words',
      selection: TextSelection(baseOffset: 4, extentOffset: 7),
    );
    final bold = NoteFormat.toggleBold(value);
    expect(bold.text, 'one\n**two** words');
    expect(bold.selection.textInside(bold.text), 'two');
    expect(NoteFormat.toggleBold(bold), value);

    final heading = NoteFormat.toggleLine(value, NoteFormat.heading);
    expect(heading.text, 'one\n# two words');
    expect(heading.selection.textInside(heading.text), 'two');
    final bullet = NoteFormat.toggleLine(heading, NoteFormat.bullet);
    expect(bullet.text, 'one\n• two words');
    expect(NoteFormat.toggleLine(bullet, NoteFormat.bullet), value);

    const start = TextEditingValue(
      text: '# a',
      selection: TextSelection.collapsed(offset: 0),
    );
    expect(NoteFormat.toggleLine(start, NoteFormat.heading).text, 'a');
    expect(
      NoteFormat.toggleBold(const TextEditingValue(text: 'a')).text,
      'a****',
    );
  });

  test('ends a bullet list on an empty bullet', () {
    TextEditingValue typed(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final formatter = BulletFormatter();
    expect(
      formatter.formatEditUpdate(typed('• a\n• '), typed('• a\n• \n')).text,
      '• a\n',
    );
    expect(formatter.formatEditUpdate(typed('a'), typed('a\n')).text, 'a\n');
  });

  test('leaves formatting marks out of plain text', () {
    expect(
      NoteFormat.plain('# Topic\n• **Key** point\n2 * 3'),
      'Topic\n• Key point\n2 * 3',
    );
    expect(countWords('# Topic\n• **Key** point'), 3);
    expect(countWords('# \n• '), 0);
    final marked = reading.copyWith(body: 'Learn **state** well');
    expect(marked.contains('learn state'), isTrue);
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

  test('orders by due date and keeps the choice', () async {
    await store.save(reading.copyWith(dueDate: () => DateTime(2027, 1, 6)));
    await store.setOrder(NoteOrder.due);
    expect(titles(store.search()), ['Reading list', 'Shopping']);

    final reopened = NoteStore(NoteStorage());
    await reopened.load();
    expect(reopened.order, NoteOrder.due);
  });

  test('forgets deleted notes after 30 days', () async {
    DeletedNote deleted(Note note, int days) => DeletedNote(
      note: note,
      deletedAt: DateTime.now().subtract(Duration(days: days)),
    );
    await NoteStorage().saveDeleted([
      deleted(reading, 29),
      deleted(shopping, 30),
    ]);
    final reopened = NoteStore(NoteStorage());
    await reopened.load();
    expect(reopened.deleted.single.note.title, 'Reading list');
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
