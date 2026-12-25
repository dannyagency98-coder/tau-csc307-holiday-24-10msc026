import 'package:app2_unit_converter/app.dart';
import 'package:app2_unit_converter/services/cgpa_storage.dart';
import 'package:app2_unit_converter/services/conversion_storage.dart';
import 'package:app2_unit_converter/state/cgpa_store.dart';
import 'package:app2_unit_converter/state/conversion_store.dart';
import 'package:app2_unit_converter/widgets/value_ruler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

String textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

Future<void> openApp(WidgetTester tester) async {
  final cgpaStore = CgpaStore(CgpaStorage());
  final conversionStore = ConversionStore(ConversionStorage());
  await Future.wait([cgpaStore.load(), conversionStore.load()]);
  await tester.pumpWidget(
    StudentToolsApp(
      key: UniqueKey(),
      cgpaStore: cgpaStore,
      conversionStore: conversionStore,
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
    await tapVisible(tester, find.text('Finish semester'));
    expect(textOf(tester, 'gpa-value'), '4.00');
    expect(find.text('4.00 over 6 units'), findsOneWidget);
    expect(find.text('CSC 307'), findsNothing);
    expect(find.text('Finish semester'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('Add it to include earlier semesters'), findsOneWidget);

    await tapVisible(tester, find.text('Finish semester'));
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 401', '6');
    expect(textOf(tester, 'gpa-value'), '4.50');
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
    });
  }
}
