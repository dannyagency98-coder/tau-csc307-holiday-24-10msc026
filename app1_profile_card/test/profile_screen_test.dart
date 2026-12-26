import 'dart:convert';

import 'package:app1_profile_card/app.dart';
import 'package:app1_profile_card/data/student_data.dart';
import 'package:app1_profile_card/models/attendance.dart';
import 'package:app1_profile_card/models/card_design.dart';
import 'package:app1_profile_card/models/class_session.dart';
import 'package:app1_profile_card/models/deadline.dart';
import 'package:app1_profile_card/models/student.dart';
import 'package:app1_profile_card/models/upcoming_class.dart';
import 'package:app1_profile_card/screens/app_shell.dart';
import 'package:app1_profile_card/screens/share_card_screen.dart';
import 'package:app1_profile_card/services/profile_storage.dart';
import 'package:app1_profile_card/services/school_storage.dart';
import 'package:app1_profile_card/state/profile_store.dart';
import 'package:app1_profile_card/state/school_store.dart';
import 'package:app1_profile_card/theme/app_theme.dart';
import 'package:app1_profile_card/widgets/status_bar_cover.dart';
import 'package:app1_profile_card/utils/contact_card_format.dart';
import 'package:app1_profile_card/utils/deadline_format.dart';
import 'package:app1_profile_card/utils/validators.dart';
import 'package:app1_profile_card/widgets/hanging_id_card.dart';
import 'package:app1_profile_card/widgets/id_card_back.dart';
import 'package:app1_profile_card/widgets/qr_code_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openApp(WidgetTester tester) async {
  final store = ProfileStore(ProfileStorage());
  final school = SchoolStore(SchoolStorage());
  await Future.wait([store.load(), school.load()]);
  await tester.pumpWidget(
    ProfileCardApp(key: UniqueKey(), store: store, school: school),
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

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

ClassSession session(String id, int weekday, int start) => ClassSession(
  id: id,
  course: 'CSC 307',
  venue: '',
  weekday: weekday,
  start: start,
  end: start + 120,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the student details', (tester) async {
    await openApp(tester);
    expect(find.text(defaultStudent.fullName), findsOneWidget);
    expect(find.text(defaultStudent.matricNumber), findsOneWidget);
    expect(find.text(defaultStudent.department), findsOneWidget);
    expect(find.text(defaultStudent.level), findsOneWidget);
    expect(find.text(defaultStudent.email), findsOneWidget);
  });

  testWidgets('turns the card over with a tap and a drag', (tester) async {
    await openApp(tester);
    expect(find.byType(IdCardBack), findsNothing);

    await tester.tap(find.byType(HangingIdCard));
    await tester.pumpAndSettle();
    expect(find.byType(IdCardBack), findsOneWidget);

    await tester.drag(find.byType(HangingIdCard), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.byType(IdCardBack), findsNothing);
  });

  testWidgets('remembers dark mode', (tester) async {
    await openApp(tester);
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

    expect(brightness(), Brightness.light);
    await openSettings(tester);
    await tapVisible(tester, find.byType(Switch));
    expect(brightness(), Brightness.dark);

    await openApp(tester);
    expect(brightness(), Brightness.dark);
  });

  testWidgets('saves edited details', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('Email')), 'wrong');
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Enter a valid email'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('Email')), 'new@tau.edu.ng');
    await tester.enterText(find.byKey(const Key('Level')), '400 Level');
    await tapVisible(tester, find.text('Save'));

    await openApp(tester);
    expect(find.text('400 Level'), findsOneWidget);
    expect(find.text('new@tau.edu.ng'), findsOneWidget);
  });

  testWidgets('warns before discarding edits', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('Level')), '500 Level');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('500 Level'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text(defaultStudent.level), findsOneWidget);
  });

  testWidgets('opens and copies contact details', (tester) async {
    final opened = <Object?>[];
    final copied = <Object?>[];
    var hasApp = true;
    final messenger = tester.binding.defaultBinaryMessenger;
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    messenger
      ..setMockMethodCallHandler(launcher, (call) async {
        if (call.method == 'launch') {
          opened.add((call.arguments as Map)['url']);
        }
        return hasApp;
      })
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text']);
        }
        return null;
      });
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(launcher, null)
        ..setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await openApp(tester);
    for (final label in ['Email', 'Phone', 'GitHub']) {
      await tapVisible(tester, find.text(label));
    }
    expect(opened, [
      'mailto:${defaultStudent.email}',
      'tel:+2349012940205',
      'https://github.com/${defaultStudent.github}',
    ]);

    await tapVisible(tester, find.byTooltip('Copy Phone'));
    expect(copied, [defaultStudent.phone]);
    expect(find.text('Phone copied'), findsOneWidget);

    hasApp = false;
    await tapVisible(tester, find.text('Email'));
    expect(find.text('No app on this phone can open that'), findsOneWidget);
  });

  testWidgets('changes and remembers the card colour', (tester) async {
    await openApp(tester);
    Color primary() =>
        Theme.of(tester.element(find.byType(Scaffold).last))
            .colorScheme
            .primary;

    await openSettings(tester);
    await tapVisible(tester, find.text('Burgundy'));
    expect(primary(), CardDesign.burgundy.colors.base);

    await openApp(tester);
    expect(primary(), CardDesign.burgundy.colors.base);
  });

  testWidgets('opens the contact QR code', (tester) async {
    await openApp(tester);
    await tapVisible(tester, find.text('Contact QR code'));
    expect(find.byType(QrCodeView), findsOneWidget);
  });

  test('writes a contact card that phones can read', () {
    final lines = toVCard(defaultStudent).split('\n');
    expect(lines.first, 'BEGIN:VCARD');
    expect(lines, contains('FN:Adhazor Daniel'));
    expect(lines, contains('TEL;TYPE=CELL:+2349012940205'));
    expect(lines, contains('TITLE:Computer Science\\, 300 Level'));
  });

  test('keeps the photo and reads awkward names safely', () {
    final photo = Uint8List.fromList([1, 2, 3]);
    final json = {...defaultStudent.toJson(), 'photo': base64Encode(photo)};
    expect(Student.fromJson(json).photo, photo);
    expect(Student.fromJson(json).toJson()['photo'], base64Encode(photo));

    final named = Student.fromJson({
      ...json,
      'fullName': ' ada  \u{1F600}bisi ',
    });
    expect(named.initials, 'A\u{1F600}');
  });

  test('checks phone numbers and tidies GitHub links', () {
    expect(Validators.phone('+234 901 294 0205'), isNull);
    expect(Validators.phone('0801-234-5678'), isNull);
    expect(Validators.phone('-------'), isNotNull);
    for (final input in ['ada', '@ada', 'https://github.com/ada/']) {
      expect(Validators.github(input), isNull);
      expect(Validators.githubName(input), 'ada');
    }
    expect(Validators.github('two words'), isNotNull);
  });

  testWidgets('plans classes and shows the next one', (tester) async {
    await openApp(tester);
    await tapVisible(tester, find.text('Add your timetable'));
    await tapVisible(tester, find.text('Add a class'));
    await tapVisible(tester, find.text('Add class'));
    expect(find.text('This is required'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('class-course')), 'csc 307');
    await tester.enterText(find.byKey(const Key('class-venue')), 'Lab 2');
    await tapVisible(tester, find.text('Add class'));
    expect(find.text('9:00 AM to 11:00 AM'), findsOneWidget);

    await tapVisible(tester, find.text('Add a class'));
    await tester.enterText(find.byKey(const Key('class-course')), 'mth 305');
    await tapVisible(tester, find.text('Add class'));
    expect(find.text('This clashes with CSC 307'), findsOneWidget);
    await tapVisible(tester, find.text('Starts'));
    final picker = find.byType(TimePickerDialog);
    final dial = find.descendant(
      of: picker,
      matching: find.byWidgetPredicate(
        (widget) => '${widget.runtimeType}' == '_Dial',
      ),
    );
    await tester.tapAt(tester.getCenter(dial) + const Offset(-50, -86.6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Add class'));
    expect(find.text('11:00 AM to 1:00 PM'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Remove MTH 305'));
    expect(find.text('MTH 305'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('MTH 305'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Remove MTH 305'));

    await openApp(tester);
    await openTab(tester, 'Timetable');
    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('Lab 2'), findsOneWidget);
  });

  testWidgets('tracks attendance against 75%', (tester) async {
    await SchoolStorage().saveTimetable([session('1', DateTime.monday, 540)]);
    await openApp(tester);
    await openTab(tester, 'Attendance');
    expect(find.text('No classes recorded yet'), findsOneWidget);

    for (final mark in ['Present', 'Missed']) {
      await tapVisible(tester, find.text(mark));
    }
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Attend the next 2 classes to reach 75%'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Do not miss the next class'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Clear CSC 307'));
    expect(find.text('No classes recorded yet'), findsOneWidget);
  });

  testWidgets('adds emergency details to the profile and card', (tester) async {
    await openApp(tester);
    await tapVisible(tester, find.text('Add emergency details'));
    await tester.enterText(find.byKey(const Key('Person to call')), 'Mum');
    await tester.enterText(find.byKey(const Key('Their phone')), '12');
    await tapVisible(tester, find.text('O+'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid phone number'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('Their phone')), '08012345678');
    await tapVisible(tester, find.text('Save'));

    await openApp(tester);
    expect(find.text('Call Mum'), findsOneWidget);
    expect(find.text('O+'), findsOneWidget);
    await tapVisible(tester, find.byType(HangingIdCard));
    expect(find.text('Blood group O+'), findsOneWidget);
    expect(find.text('Emergency: Mum 08012345678'), findsOneWidget);
  });

  testWidgets('shares the card as a picture', (tester) async {
    Uint8List? picture;
    String? name;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(CardDesign.forest),
        home: ShareCardScreen(
          student: defaultStudent,
          onShare: (shared, sharedName, _) async {
            picture = shared;
            name = sharedName;
          },
        ),
      ),
    );
    await tester.ensureVisible(find.text('Share picture'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Share picture'));
      for (var i = 0; i < 100 && picture == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    expect(picture!.sublist(1, 4), 'PNG'.codeUnits);
    expect(name, 'Adhazor_Daniel_ID.png');
  });

  testWidgets('says when the picture could not be shared', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(CardDesign.forest),
        home: ShareCardScreen(
          student: defaultStudent,
          onShare: (_, _, _) => throw Exception('no share sheet'),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Share picture'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Share picture'));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pumpAndSettle();
    expect(find.text('The picture could not be shared'), findsOneWidget);
  });

  testWidgets('covers the status bar once the page scrolls', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 90);
    addTearDown(tester.view.reset);
    await openApp(tester);
    double coverOpacity() {
      final cover = find.descendant(
        of: find.byType(StatusBarCover),
        matching: find.byWidgetPredicate(
          (widget) => widget is ColoredBox && widget.child == null,
        ),
      );
      return tester
          .widgetList<ColoredBox>(cover)
          .singleWhere((box) => tester.getSize(find.byWidget(box)).height == 30)
          .color
          .a;
    }

    expect(coverOpacity(), 0);
    await tester.ensureVisible(find.text('Contact QR code'));
    await tester.pumpAndSettle();
    expect(coverOpacity(), 1);
  });

  test('finds the next class across the week', () {
    final sessions = [
      session('monday', DateTime.monday, 9 * 60),
      session('wednesday', DateTime.wednesday, 14 * 60),
    ];
    UpcomingClass find(DateTime now) => UpcomingClass.find(sessions, now)!;

    final duringClass = find(DateTime(2027, 1, 4, 10));
    expect(duringClass.session.id, 'monday');
    expect(duringClass.isOngoing, isTrue);

    final afterClass = find(DateTime(2027, 1, 4, 11));
    expect(afterClass.session.id, 'wednesday');
    expect(afterClass.daysAway, 2);

    expect(find(DateTime(2027, 1, 7)).session.id, 'monday');
    expect(
      UpcomingClass.find(
        sessions.take(1).toList(),
        DateTime(2027, 1, 4, 12),
      )!.daysAway,
      7,
    );
    expect(UpcomingClass.find(const [], DateTime(2027)), isNull);
  });

  test('works out how many classes keep 75%', () {
    expect(const Attendance(present: 3, missed: 1).classesToSpare, 0);
    expect(const Attendance(present: 6, missed: 1).classesToSpare, 1);
    expect(const Attendance(present: 2, missed: 3).classesToRecover, 7);
    expect(const Attendance(present: 9, missed: 3).isEnough, isTrue);
  });

  test('reads profiles saved before emergency details existed', () {
    final json = defaultStudent.toJson()
      ..remove('emergencyName')
      ..remove('emergencyPhone')
      ..remove('bloodGroup');
    expect(Student.fromJson(json).hasEmergencyDetails, isFalse);
  });

  testWidgets('adds, finishes and removes a deadline', (tester) async {
    await openApp(tester);
    await openTab(tester, 'Deadlines');
    expect(find.text('No deadlines yet'), findsOneWidget);
    await tapVisible(tester, find.text('Add a deadline'));
    await tapVisible(tester, find.text('Add deadline'));
    expect(find.text('This is required'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('deadline-title')),
      'Flutter apps',
    );
    await tapVisible(tester, find.text('Project'));
    await tapVisible(tester, find.text('Add deadline'));
    expect(find.text('7 days left'), findsOneWidget);
    expect(find.textContaining('Project, '), findsOneWidget);

    await openApp(tester);
    expect(find.text('Flutter apps'), findsOneWidget);
    await tapVisible(tester, find.text('Flutter apps'));
    await tapVisible(tester, find.byType(Checkbox));
    expect(find.text('All caught up'), findsOneWidget);
    expect(find.text('Finished'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Remove Flutter apps'));
    expect(find.text('No deadlines yet'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter apps'), findsOneWidget);
  });

  test('counts the days to a deadline', () {
    final deadline = Deadline(
      id: '1',
      title: 'Holiday project',
      kind: DeadlineKind.project,
      date: DateTime(2027, 1, 1),
    );
    expect(deadline.daysLeft(DateTime(2026, 12, 26, 23, 59)), 6);
    expect(deadline.daysLeft(DateTime(2027, 1, 1, 18)), 0);
    expect(deadline.daysLeft(DateTime(2027, 1, 2)), -1);
    expect(formatDaysLeft(1), 'Tomorrow');
    expect(formatDaysLeft(-1), '1 day late');
  });

  testWidgets('keeps the data when a backup is damaged', (tester) async {
    await SchoolStorage().saveTimetable([session('1', DateTime.monday, 540)]);
    await openApp(tester);
    await openSettings(tester);
    await tapVisible(tester, find.text('Restore a backup'));
    await tester.enterText(
      find.byKey(const Key('backup-input')),
      '{"app":"student-id","data":{"darkMode":"yes"}}',
    );
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.textContaining('This backup is damaged'), findsOneWidget);

    await openApp(tester);
    expect(find.text('CSC 307'), findsOneWidget);
  });

  testWidgets('copies, erases and restores a backup', (tester) async {
    var copied = '';
    mockClipboard(tester, (text) => copied = text);
    await SchoolStorage().saveTimetable([session('1', DateTime.monday, 540)]);
    await openApp(tester);

    await openSettings(tester);
    await tapVisible(tester, find.text('Copy a backup'));
    expect(find.textContaining('Backup copied'), findsOneWidget);
    await tapVisible(tester, find.text('Erase everything'));
    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsNothing);
    expect(find.text('Add your timetable'), findsOneWidget);

    await openSettings(tester);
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
    expect(find.text('CSC 307'), findsOneWidget);
  });

  testWidgets('goes back to the ID page before leaving', (tester) async {
    await openApp(tester);
    await openTab(tester, 'Attendance');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HangingIdCard), findsOneWidget);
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

      await SchoolStorage().saveTimetable([session('1', DateTime.monday, 540)]);
      await openApp(tester);
      await tapVisible(tester, find.text('Contact QR code'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Share card'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      for (final page in ['Edit profile', 'Settings']) {
        await tapVisible(tester, find.byTooltip(page));
        expect(tester.takeException(), isNull);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }

      await openTab(tester, 'Timetable');
      await tapVisible(tester, find.text('CSC 307'));
      await tapVisible(tester, find.text('Ends'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Save changes'));
      await openTab(tester, 'Attendance');
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Deadlines');
      await tapVisible(tester, find.text('Add a deadline'));
      await tester.enterText(
        find.byKey(const Key('deadline-title')),
        'A long deadline title for a small screen',
      );
      await tapVisible(tester, find.byIcon(Icons.event_rounded));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Add deadline'));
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
