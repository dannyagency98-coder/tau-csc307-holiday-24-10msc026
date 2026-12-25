import 'dart:convert';

import 'package:app1_profile_card/app.dart';
import 'package:app1_profile_card/data/student_data.dart';
import 'package:app1_profile_card/models/card_design.dart';
import 'package:app1_profile_card/models/student.dart';
import 'package:app1_profile_card/services/profile_storage.dart';
import 'package:app1_profile_card/state/profile_store.dart';
import 'package:app1_profile_card/utils/contact_card_format.dart';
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
  await store.load();
  await tester.pumpWidget(ProfileCardApp(key: UniqueKey(), store: store));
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
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    expect(brightness(), Brightness.light);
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
        Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary;

    await tapVisible(tester, find.text('Burgundy'));
    expect(primary(), CardDesign.burgundy.colors.base);

    await openApp(tester);
    expect(primary(), CardDesign.burgundy.colors.base);
  });

  testWidgets('opens the contact QR code', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Show contact QR code'));
    await tester.pumpAndSettle();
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
      await tester.tap(find.byTooltip('Show contact QR code'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit profile'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
