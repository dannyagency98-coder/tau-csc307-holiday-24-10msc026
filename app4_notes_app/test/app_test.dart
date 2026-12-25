import 'package:app4_notes_app/app.dart';
import 'package:app4_notes_app/models/note_color.dart';
import 'package:app4_notes_app/services/note_storage.dart';
import 'package:app4_notes_app/state/note_store.dart';
import 'package:app4_notes_app/widgets/checklist_editor.dart';
import 'package:app4_notes_app/widgets/note_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openApp(WidgetTester tester) async {
  final store = NoteStore(NoteStorage());
  await store.load();
  await tester.pumpWidget(OfflineNotesApp(key: UniqueKey(), store: store));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> addNote(WidgetTester tester, String title, String body) async {
  await tester.tap(find.text('New note'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('title-input')), title);
  await tester.enterText(find.byKey(const Key('body-input')), body);
  await tapVisible(tester, find.text('Save'));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('creates a note that survives a restart', (tester) async {
    await openApp(tester);
    expect(find.text('No notes yet'), findsOneWidget);
    await addNote(tester, 'Exam plan', 'Revise Flutter');

    await openApp(tester);
    expect(find.text('Exam plan'), findsOneWidget);
    expect(find.text('Revise Flutter'), findsOneWidget);
  });

  testWidgets('edits, deletes and restores a note', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');

    await tapVisible(tester, find.text('Exam plan'));
    await tester.enterText(find.byKey(const Key('title-input')), 'New plan');
    await tapVisible(tester, find.text('Save'));
    expect(find.text('New plan'), findsOneWidget);

    await tapVisible(tester, find.text('New plan'));
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('New plan'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('New plan'), findsOneWidget);
  });

  testWidgets('changes the colour of a note', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');
    await tapVisible(tester, find.text('Exam plan'));
    await tester.tap(find.byTooltip('Mint'));
    await tapVisible(tester, find.text('Save'));

    final card = tester.widget<NoteCard>(find.byType(NoteCard));
    expect(card.note.color, NoteColor.mint);
  });

  testWidgets('adds a checklist and ticks it from the card', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('title-input')), 'Shopping');
    await tapVisible(tester, find.text('Add a checklist'));
    await tester.enterText(
      find.descendant(
        of: find.byType(ChecklistEditor),
        matching: find.byType(TextField),
      ),
      'Rice',
    );
    await tapVisible(tester, find.text('Save'));

    await tapVisible(tester, find.text('Rice'));
    final card = tester.widget<NoteCard>(find.byType(NoteCard));
    expect(card.note.checklist.single.isDone, isTrue);
  });

  testWidgets('sets and removes a due date', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', '');
    await tapVisible(tester, find.text('Exam plan'));
    await tapVisible(tester, find.text('Add due date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Due today'), findsOneWidget);
    expect(find.text('Due 1'), findsOneWidget);
    expect(find.text('1 of 1 left to do, 1 due now'), findsOneWidget);

    await tapVisible(tester, find.text('Exam plan'));
    await tapVisible(tester, find.byTooltip('Remove due date'));
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Due today'), findsNothing);
  });

  testWidgets('searches while typing', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');
    await addNote(tester, 'Shopping', 'Rice and tomatoes');

    await tester.enterText(find.byKey(const Key('search-input')), 'tomato');
    await tester.pump();
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Exam plan'), findsNothing);
  });

  testWidgets('marks notes as done and pinned', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', '');
    await tapVisible(tester, find.byType(Checkbox));
    await tapVisible(tester, find.byTooltip('Pin'));
    expect(find.text('Done 1'), findsOneWidget);
    expect(find.byTooltip('Unpin'), findsOneWidget);
  });

  testWidgets('warns before discarding changes', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('title-input')), 'Draft');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('shows a new note even when a filter is on', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', '');
    await tapVisible(tester, find.text('Due 0'));
    await tester.enterText(find.byKey(const Key('search-input')), 'exam');
    await addNote(tester, 'Buy bread', '');
    expect(find.text('Buy bread'), findsOneWidget);
    expect(find.text('All 2'), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(844, 390), Size(1280, 800)]) {
    testWidgets('fits ${size.width}x${size.height} with large text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await openApp(tester);
      await addNote(tester, 'A long title for a small screen', 'Body text');
      expect(tester.takeException(), isNull);
    });
  }
}
