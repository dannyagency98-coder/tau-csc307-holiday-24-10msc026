import 'package:app4_notes_app/app.dart';
import 'package:app4_notes_app/models/calendar_month.dart';
import 'package:app4_notes_app/models/checklist_item.dart';
import 'package:app4_notes_app/models/note_color.dart';
import 'package:app4_notes_app/models/note_label.dart';
import 'package:app4_notes_app/screens/app_shell.dart';
import 'package:app4_notes_app/services/note_storage.dart';
import 'package:app4_notes_app/services/settings_storage.dart';
import 'package:app4_notes_app/state/note_store.dart';
import 'package:app4_notes_app/state/settings_store.dart';
import 'package:app4_notes_app/utils/note_text.dart';
import 'package:app4_notes_app/widgets/checklist_editor.dart';
import 'package:app4_notes_app/widgets/note_card.dart';
import 'package:app4_notes_app/widgets/note_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openApp(WidgetTester tester) async {
  final store = NoteStore(NoteStorage());
  final settings = SettingsStore(SettingsStorage());
  await Future.wait([store.load(), settings.load()]);
  await tester.pumpWidget(
    OfflineNotesApp(key: UniqueKey(), store: store, settings: settings),
  );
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

Future<void> openTab(WidgetTester tester, String label) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final isWide = find.byType(NavigationRail).evaluate().isNotEmpty;
  await tester.tap(
    find.descendant(
      of: find.byType(isWide ? NavigationRail : NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void mockClipboard(WidgetTester tester, ValueChanged<String> onCopied) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        onCopied((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
}

void mockShare(
  WidgetTester tester,
  ValueChanged<Map<Object?, Object?>> onShare,
) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/share'),
    (call) async {
      onShare(call.arguments as Map<Object?, Object?>);
      return 'done';
    },
  );
}

Future<void> chooseAction(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('More'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

Future<void> openNewNote(WidgetTester tester) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
}

TextEditingController bodyController(WidgetTester tester) {
  return tester
      .widget<TextFormField>(find.byKey(const Key('body-input')))
      .controller!;
}

Future<void> addNote(WidgetTester tester, String title, String body) async {
  await openNewNote(tester);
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
    await chooseAction(tester, 'Delete');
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
    await openNewNote(tester);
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
    await openNewNote(tester);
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

  testWidgets('switches between boxes and a list', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');
    expect(find.byType(NoteCard), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Show as a list'));
    expect(find.byType(NoteCard), findsNothing);
    expect(find.byType(NoteRow), findsOneWidget);
    await tapVisible(tester, find.byType(Checkbox));
    expect(find.text('Done 1'), findsOneWidget);

    await openApp(tester);
    expect(find.byType(NoteRow), findsOneWidget);
  });

  testWidgets('sorts notes by title', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Apples', '');
    await addNote(tester, 'Zebra', '');
    await tapVisible(tester, find.byTooltip('Show as a list'));
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Zebra'), lessThan(top('Apples')));

    await tapVisible(tester, find.text('Last edited'));
    await tester.tap(find.text('Title A to Z').last);
    await tester.pumpAndSettle();
    expect(top('Apples'), lessThan(top('Zebra')));
  });

  testWidgets('labels a note and filters by label', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Buy bread', '');
    await addNote(tester, 'Exam plan', '');
    await tapVisible(tester, find.text('Exam plan'));
    await tapVisible(tester, find.text('Add label'));
    await tester.tap(find.text('School'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save'));

    await tapVisible(tester, find.text('School 1'));
    expect(find.text('Exam plan'), findsOneWidget);
    expect(find.text('Buy bread'), findsNothing);

    await tapVisible(tester, find.text('Exam plan'));
    await tapVisible(tester, find.byTooltip('Remove label'));
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Buy bread'), findsOneWidget);
    expect(find.text('School 1'), findsNothing);
  });

  testWidgets('restores a deleted note or removes it for good', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Exam plan', '');
    await addNote(tester, 'Buy bread', '');
    for (final title in ['Exam plan', 'Buy bread']) {
      await tapVisible(tester, find.text(title));
      await chooseAction(tester, 'Delete');
    }

    await openApp(tester);
    await openTab(tester, 'Deleted');
    expect(find.text('30 days left'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Restore Exam plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Buy bread for good'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notes you delete'), findsOneWidget);

    await openTab(tester, 'Notes');
    expect(find.text('Exam plan'), findsOneWidget);
    expect(find.text('Buy bread'), findsNothing);
  });

  testWidgets('plans a note on a calendar day', (tester) async {
    await openApp(tester);
    await openTab(tester, 'Calendar');
    expect(find.text('Nothing is due on this day.'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add for this day'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('title-input')), 'Resume');
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Resume'), findsOneWidget);

    final now = DateTime.now();
    final store = tester
        .widget<OfflineNotesApp>(find.byType(OfflineNotesApp))
        .store;
    expect(store.dueOn(DateTime(now.year, now.month + 1, 15)), hasLength(1));

    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsNothing);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('leaves an untouched calendar note without asking', (
    tester,
  ) async {
    await openApp(tester);
    await openTab(tester, 'Calendar');
    await tester.tap(find.text('Add for this day'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Add for this day'), findsOneWidget);
  });

  testWidgets('shares and copies a note', (tester) async {
    String? shared;
    mockShare(tester, (arguments) => shared = arguments['text'] as String?);
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');
    await tapVisible(tester, find.text('Exam plan'));
    expect(find.textContaining('2 words'), findsOneWidget);
    await chooseAction(tester, 'Share');
    expect(shared, 'Exam plan\nRevise Flutter');

    await chooseAction(tester, 'Make a copy');
    expect(find.text('Exam plan'), findsOneWidget);
    expect(find.text('Exam plan copy'), findsOneWidget);
  });

  test('lays out calendar months from Monday', () {
    final january = const CalendarMonth(2027, 1).weeks;
    expect(january, hasLength(5));
    expect(january.first.indexOf(DateTime(2027, 1, 1)), 4);
    expect(january.last.last, DateTime(2027, 1, 31));
    expect(const CalendarMonth(2027, 2).weeks, hasLength(4));
    expect(const CalendarMonth(2026, 12).shifted(1).firstDay, DateTime(2027));
    expect(const CalendarMonth(2027, 1).shifted(-1).month, 12);
  });

  test('writes a note and its list as text', () {
    expect(
      noteAsText(
        title: 'Shopping',
        body: '',
        checklist: const [
          ChecklistItem(text: 'Bread', isDone: true),
          ChecklistItem(text: 'Eggs'),
        ],
      ),
      'Shopping\n☑ Bread\n☐ Eggs',
    );
    expect(countWords('  one two\nthree '), 3);
    expect(countWords(''), 0);
  });

  testWidgets('starts a note from a template', (tester) async {
    await openApp(tester);
    await openNewNote(tester);
    await tapVisible(tester, find.text('Packing list'));
    expect(find.text('Start from a template'), findsNothing);
    expect(find.text('Personal'), findsOneWidget);
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Packing'), findsOneWidget);
    expect(find.text('Charger'), findsOneWidget);

    await openNewNote(tester);
    await tester.enterText(find.byKey(const Key('title-input')), 'My own');
    await tester.pumpAndSettle();
    expect(find.text('Start from a template'), findsNothing);
  });

  testWidgets('formats text and takes it back', (tester) async {
    await openApp(tester);
    await openNewNote(tester);
    await tester.enterText(find.byKey(const Key('title-input')), 'Lecture');
    await tester.tap(find.byKey(const Key('body-input')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('body-input')), 'Widgets');
    await tester.pump(const Duration(seconds: 1));
    final body = bodyController(tester);
    body.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
    await tester.tap(find.byTooltip('Bold'));
    await tester.pump(const Duration(seconds: 1));
    expect(body.text, '**Widgets**');
    await tester.tap(find.byTooltip('Undo'));
    await tester.pump(const Duration(seconds: 1));
    expect(body.text, 'Widgets');
    await tester.tap(find.byTooltip('Redo'));
    await tester.pump(const Duration(seconds: 1));
    expect(body.text, '**Widgets**');
    await tester.tap(find.byTooltip('Heading'));
    await tester.pumpAndSettle();
    expect(body.text, '# **Widgets**');

    await tester.tap(find.byTooltip('Show colours'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bold'), findsNothing);
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Widgets'), findsOneWidget);
  });

  testWidgets('continues a bullet list on a new line', (tester) async {
    await openApp(tester);
    await openNewNote(tester);
    final field = find.byKey(const Key('body-input'));
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bullet list'));
    await tester.pumpAndSettle();
    final body = bodyController(tester);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '• Rice\n',
        selection: TextSelection.collapsed(offset: 7),
      ),
    );
    await tester.pump();
    expect(body.text, '• Rice\n');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '• Rice',
        selection: TextSelection.collapsed(offset: 6),
      ),
    );
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '• Rice\n',
        selection: TextSelection.collapsed(offset: 7),
      ),
    );
    await tester.pump();
    expect(body.text, '• Rice\n• ');
  });

  testWidgets('moves a repeating note to its next date', (tester) async {
    await openApp(tester);
    await openNewNote(tester);
    await tester.enterText(find.byKey(const Key('title-input')), 'Revise');
    expect(find.text('Repeat'), findsNothing);
    await tapVisible(tester, find.text('Add due date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Repeat'));
    await tester.tap(find.text('Every day'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Due today'), findsOneWidget);

    await tapVisible(tester, find.byType(Checkbox));
    expect(find.text('Done. Due tomorrow'), findsOneWidget);
    expect(find.text('Due tomorrow'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Due today'), findsOneWidget);
  });

  testWidgets('archives a note and moves it back', (tester) async {
    await openApp(tester);
    await addNote(tester, 'Old timetable', '');
    await tapVisible(tester, find.text('Old timetable'));
    await chooseAction(tester, 'Archive');
    expect(find.text('Old timetable archived'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await openApp(tester);
    expect(find.text('No notes yet'), findsOneWidget);
    await openTab(tester, 'Archive');
    await tapVisible(tester, find.byTooltip('Move Old timetable back'));
    await openTab(tester, 'Notes');
    expect(find.text('Old timetable'), findsOneWidget);
  });

  testWidgets('works on several notes at once', (tester) async {
    await openApp(tester);
    for (final title in ['First', 'Second', 'Third']) {
      await addNote(tester, title, '');
    }
    await tester.ensureVisible(find.text('First'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('First'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Second'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Label selected'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ideas').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Label selected'), findsNothing);
    final store = tester
        .widget<OfflineNotesApp>(find.byType(OfflineNotesApp))
        .store;
    expect(store.search(label: NoteLabel.ideas), hasLength(2));

    await tapVisible(tester, find.byTooltip('Select notes'));
    await tester.tap(find.bySemanticsLabel('First'));
    await tester.tap(find.bySemanticsLabel('Third'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete selected'));
    await tester.pumpAndSettle();
    expect(find.text('2 notes deleted'), findsOneWidget);
    expect(store.search(), hasLength(1));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.search(), hasLength(3));

    await tapVisible(tester, find.byTooltip('Select notes'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Stop selecting'), findsNothing);
  });

  testWidgets('remembers the chosen appearance', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Dark'));
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    expect(brightness(), Brightness.dark);

    await openApp(tester);
    expect(brightness(), Brightness.dark);
  });

  testWidgets('copies, erases and restores a backup', (tester) async {
    var copied = '';
    mockClipboard(tester, (text) => copied = text);
    await openApp(tester);
    await addNote(tester, 'Exam plan', 'Revise Flutter');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Copy a backup'));
    expect(find.textContaining('Backup copied'), findsOneWidget);
    await tapVisible(tester, find.text('Erase everything'));
    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Restore a backup'));
    await tester.enterText(find.byKey(const Key('backup-input')), 'hello');
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.text('This is not a backup from this app'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('backup-input')), copied);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Exam plan'), findsOneWidget);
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
      await tapVisible(tester, find.byTooltip('Show as a list'));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.textContaining('A long title'));
      await tapVisible(tester, find.text('Add label'));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Ideas'));
      await chooseAction(tester, 'Delete');
      await openTab(tester, 'Deleted');
      expect(tester.takeException(), isNull);
      await tapVisible(
        tester,
        find.byTooltip('Restore A long title for a small screen'),
      );
      await openTab(tester, 'Notes');
      await tapVisible(tester, find.byTooltip('Select notes'));
      await tapVisible(
        tester,
        find.bySemanticsLabel('A long title for a small screen'),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Archive selected'));
      await tester.pumpAndSettle();
      await openTab(tester, 'Archive');
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Notes');
      await openNewNote(tester);
      await tapVisible(tester, find.text('Lecture notes'));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.byKey(const Key('body-input')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Bold'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Save'));
      await openTab(tester, 'Calendar');
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Notes');
      await tapVisible(tester, find.byTooltip('Settings'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('refreshes the pages when the app is opened again', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          pages: [
            for (final label in ['One', 'Two'])
              (
                icon: Icons.circle_outlined,
                selectedIcon: Icons.circle,
                label: label,
                build: (_) => Builder(
                  builder: (_) {
                    builds++;
                    return Text('Page $label');
                  },
                ),
              ),
          ],
        ),
      ),
    );
    final before = builds;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(builds, before + 2);
  });
}
