import 'package:app2_unit_converter/app.dart';
import 'package:app2_unit_converter/services/cgpa_storage.dart';
import 'package:app2_unit_converter/services/conversion_storage.dart';
import 'package:app2_unit_converter/services/settings_storage.dart';
import 'package:app2_unit_converter/state/cgpa_store.dart';
import 'package:app2_unit_converter/state/conversion_store.dart';
import 'package:app2_unit_converter/state/settings_store.dart';
import 'package:app2_unit_converter/widgets/cgpa_trend.dart';
import 'package:app2_unit_converter/widgets/value_ruler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

String textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

Future<void> openApp(WidgetTester tester) async {
  final cgpaStore = CgpaStore(CgpaStorage());
  final conversionStore = ConversionStore(ConversionStorage());
  final settings = SettingsStore(SettingsStorage());
  await Future.wait([
    cgpaStore.load(),
    conversionStore.load(),
    settings.load(),
  ]);
  await tester.pumpWidget(
    StudentToolsApp(
      key: UniqueKey(),
      cgpaStore: cgpaStore,
      conversionStore: conversionStore,
      settings: settings,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openCgpaTab(WidgetTester tester) async {
  await openApp(tester);
  await tapVisible(tester, find.text('CGPA'));
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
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

Future<void> addCourse(
  WidgetTester tester,
  String code,
  String units, {
  String grade = 'A',
}) async {
  await tapVisible(tester, find.text('Add a course'));
  await tester.enterText(find.byKey(const Key('course-code')), code);
  await tester.enterText(find.byKey(const Key('course-units')), units);
  await tapVisible(tester, find.byKey(Key('grade-$grade')));
  await tapVisible(tester, find.text('Add course'));
}

Future<void> finishSemester(WidgetTester tester, {String? name}) async {
  await tapVisible(tester, find.text('Finish semester'));
  if (name != null) {
    await tester.enterText(find.byKey(const Key('semester-name')), name);
  }
  await tapVisible(tester, find.text('Finish'));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('converts while typing and after a swap', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byKey(const Key('converter-input')), '100');
    await tester.pump();
    expect(textOf(tester, 'converter-result'), '212');

    await tester.tap(find.byTooltip('Swap units'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'converter-result'), '37.7778');
  });

  testWidgets('dragging the ruler changes the value', (tester) async {
    await openApp(tester);
    await tester.drag(find.byType(ValueRuler), const Offset(-110, 0));
    await tester.pumpAndSettle();
    final input = tester.widget<TextField>(
      find.byKey(const Key('converter-input')),
    );
    expect(double.parse(input.controller!.text), greaterThan(25));
  });

  testWidgets('the ruler stops at zero for lengths', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ValueRuler), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'converter-result'), '0');
  });

  testWidgets('shows errors instead of crashing on bad input', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();

    final input = find.byKey(const Key('converter-input'));
    await tester.enterText(input, 'abc');
    await tester.pump();
    expect(find.text('Enter a valid number'), findsOneWidget);

    await tester.enterText(input, '-5');
    await tester.pump();
    expect(find.text('Length cannot be negative'), findsOneWidget);
    expect(textOf(tester, 'converter-result'), '–');
  });

  testWidgets('saves a conversion and opens it later', (tester) async {
    tester.view.physicalSize = const Size(393, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await openApp(tester);
    await tester.enterText(find.byKey(const Key('converter-input')), '100');
    await tester.pump();
    await tester.tap(find.byTooltip('Save conversion'));
    await tester.pumpAndSettle();

    await openApp(tester);
    expect(textOf(tester, 'converter-result'), '77');
    await tester.tap(find.textContaining('100 °C'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'converter-result'), '212');

    await tester.tap(find.byTooltip('Remove saved conversion'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('adds, removes and restores courses', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'csc 307', '3');
    expect(textOf(tester, 'gpa-value'), '5.00');

    await addCourse(tester, 'GST 301', '1', grade: 'C');
    expect(textOf(tester, 'gpa-value'), '4.50');

    await tapVisible(tester, find.byTooltip('Remove GST 301'));
    expect(textOf(tester, 'gpa-value'), '5.00');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'gpa-value'), '4.50');
  });

  testWidgets('edits a course and keeps it after a restart', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3');

    await tapVisible(tester, find.text('CSC 307'));
    await tapVisible(tester, find.byKey(const Key('grade-B')));
    await tapVisible(tester, find.text('Save changes'));
    expect(textOf(tester, 'gpa-value'), '4.00');

    await openCgpaTab(tester);
    expect(textOf(tester, 'gpa-value'), '4.00');
  });

  testWidgets('blocks incomplete or negative courses', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, '', '-3');
    expect(find.text('Enter a course'), findsOneWidget);
    expect(find.text('Use 1 to 12'), findsOneWidget);
  });

  testWidgets('includes a previous CGPA', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3');
    await tapVisible(tester, find.text('Previous CGPA'));
    await tester.enterText(find.byKey(const Key('previous-cgpa')), '3');
    await tester.enterText(find.byKey(const Key('previous-units')), '3');
    await tapVisible(tester, find.text('Save CGPA'));
    expect(textOf(tester, 'gpa-value'), '4.00');
  });

  testWidgets('finishes a semester and can undo it', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3');
    await addCourse(tester, 'GST 301', '3', grade: 'C');
    await finishSemester(tester);
    expect(textOf(tester, 'gpa-value'), '4.00');
    expect(find.text('4.00 over 6 units'), findsOneWidget);
    expect(find.text('CSC 307'), findsNothing);
    expect(find.text('Finish semester'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('Add it to include earlier semesters'), findsOneWidget);

    await finishSemester(tester);
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 401', '6');
    expect(textOf(tester, 'gpa-value'), '4.50');
  });

  testWidgets('keeps finished semesters and reopens the last', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 301', '3', grade: 'B');
    await finishSemester(tester, name: 'First semester');
    await addCourse(tester, 'CSC 302', '3');
    await finishSemester(tester);

    await openCgpaTab(tester);
    await tapVisible(tester, find.text('Semesters'));
    expect(find.byType(CgpaTrend), findsOneWidget);
    expect(find.text('GPA 4.00, 1 course, 3 units'), findsOneWidget);
    await tapVisible(tester, find.text('First semester'));
    expect(find.text('CSC 301'), findsOneWidget);
    expect(find.text('Reopen semester'), findsNothing);

    await tapVisible(tester, find.text('Semester 2'));
    await tapVisible(tester, find.text('Reopen semester'));
    expect(find.text('1 semester finished'), findsOneWidget);
    expect(find.text('CSC 302'), findsOneWidget);
    expect(find.text('4.00 over 3 units'), findsOneWidget);
  });

  testWidgets('works out the grade from a score', (tester) async {
    await openCgpaTab(tester);
    await tapVisible(tester, find.text('Add a course'));
    await tester.enterText(find.byKey(const Key('course-code')), 'csc 307');
    await tester.enterText(find.byKey(const Key('course-units')), '2');
    await tester.enterText(find.byKey(const Key('course-score')), '101');
    await tapVisible(tester, find.text('Add course'));
    expect(find.text('Use 0 to 100'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('course-score')), '64');
    await tapVisible(tester, find.text('Add course'));
    expect(find.text('2 units, 8 points, scored 64'), findsOneWidget);
    expect(textOf(tester, 'gpa-value'), '4.00');

    await tapVisible(tester, find.text('CSC 307'));
    await tapVisible(tester, find.byKey(const Key('grade-A')));
    await tapVisible(tester, find.text('Save changes'));
    expect(find.text('2 units, 10 points'), findsOneWidget);
  });

  testWidgets('converts the newer categories', (tester) async {
    await openApp(tester);
    for (final (category, result) in [
      ('Area', '10.7639'),
      ('Volume', '0.264172'),
      ('Speed', '0.621371'),
      ('Time', '60'),
      ('Data', '1,000'),
    ]) {
      await tapVisible(tester, find.text(category));
      await tester.enterText(find.byKey(const Key('converter-input')), '1');
      await tester.pumpAndSettle();
      expect(textOf(tester, 'converter-result'), result);
    }
  });

  testWidgets('plans for a target CGPA', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3', grade: 'B');
    await tapVisible(tester, find.text('Set a target CGPA'));
    await tester.enterText(find.byKey(const Key('target-cgpa')), '4.5');
    await tester.enterText(find.byKey(const Key('target-units')), '6');
    await tapVisible(tester, find.text('Set target'));
    expect(textOf(tester, 'required-gpa'), '4.75');

    await openCgpaTab(tester);
    expect(textOf(tester, 'required-gpa'), '4.75');
  });

  testWidgets('reopens a saved conversion with every decimal', (tester) async {
    tester.view.physicalSize = const Size(393, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(tester);
    final input = find.byKey(const Key('converter-input'));
    await tester.enterText(input, '1.23456');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save conversion'));
    await tester.enterText(input, '7');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('1.2346 °C', findRichText: true));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(input).controller!.text, '1.23456');
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
  });

  testWidgets('a target that needs exactly 5.00 is reachable', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3', grade: 'B');
    await tapVisible(tester, find.text('Set a target CGPA'));
    await tester.enterText(find.byKey(const Key('target-cgpa')), '4.7');
    await tester.enterText(find.byKey(const Key('target-units')), '7');
    await tapVisible(tester, find.text('Set target'));
    expect(textOf(tester, 'required-gpa'), '5.00');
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

  testWidgets('shows the formula and follows the decimal places', (
    tester,
  ) async {
    await openApp(tester);
    expect(textOf(tester, 'converter-formula'), '°F = °C × 1.8 + 32');
    await tapVisible(tester, find.text('Length'));
    await tester.enterText(find.byKey(const Key('converter-input')), '1');
    await tester.pumpAndSettle();
    expect(textOf(tester, 'converter-formula'), '1 m = 3.2808 ft');

    await tapVisible(tester, find.byTooltip('Settings'));
    await tapVisible(tester, find.text('2'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'converter-formula'), '1 m = 3.28 ft');

    await openApp(tester);
    await tapVisible(tester, find.text('Length'));
    expect(textOf(tester, 'converter-formula'), '1 m = 3.28 ft');
  });

  testWidgets('opens the grade guide', (tester) async {
    await openCgpaTab(tester);
    await tapVisible(tester, find.text('Grade guide'));
    expect(find.text('70 to 100'), findsOneWidget);
    expect(find.text('45 to 49'), findsOneWidget);
    expect(find.text('3.50 to 4.49'), findsOneWidget);
  });

  testWidgets('uses the right word for one unit and one point', (tester) async {
    String? shared;
    mockShare(tester, (arguments) => shared = arguments['text'] as String?);
    await openCgpaTab(tester);
    await addCourse(tester, 'GST 301', '1', grade: 'E');
    expect(find.text('1 unit, 1 point'), findsOneWidget);
    await tapVisible(tester, find.text('Share my result'));
    expect(shared, endsWith('GST 301: E, 1 unit'));
  });

  testWidgets('shares the result as a message', (tester) async {
    String? shared;
    mockShare(tester, (arguments) => shared = arguments['text'] as String?);
    await openCgpaTab(tester);
    expect(find.text('Share my result'), findsNothing);
    await addCourse(tester, 'CSC 307', '3');
    await tapVisible(tester, find.text('Share my result'));
    expect(shared, 'GPA: 5.00, First Class\nCSC 307: A, 3 units');
  });

  testWidgets('copies, erases and restores a backup', (tester) async {
    var copied = '';
    mockClipboard(tester, (text) => copied = text);
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Copy a backup'));
    expect(find.textContaining('Backup copied'), findsOneWidget);
    await tapVisible(tester, find.text('Erase everything'));
    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsNothing);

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
    expect(find.text('CSC 307'), findsOneWidget);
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

      await openCgpaTab(tester);
      await addCourse(tester, 'CSC 307', '3');
      expect(tester.takeException(), isNull);
      await finishSemester(tester, name: 'First semester 300 level');
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Semesters'));
      await tapVisible(tester, find.text('First semester 300 level'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Grade guide'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byTooltip('Settings'));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Restore a backup'));
      expect(tester.takeException(), isNull);
    });
  }
}
