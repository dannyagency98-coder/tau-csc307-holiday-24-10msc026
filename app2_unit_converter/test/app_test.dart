import 'package:app2_unit_converter/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

Future<void> openCgpaTab(WidgetTester tester) async {
  await tester.pumpWidget(const StudentToolsApp());
  await tester.tap(find.text('CGPA'));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> addCourse(
  WidgetTester tester,
  String code,
  String units, {
  String? grade,
}) async {
  await tester.enterText(find.byKey(const Key('course-code')), code);
  await tester.enterText(find.byKey(const Key('course-units')), units);
  if (grade != null) {
    await tapVisible(tester, find.byKey(const Key('course-grade')));
    await tester.tap(find.text(grade).last);
    await tester.pumpAndSettle();
  }
  await tapVisible(tester, find.text('Add course'));
}

void main() {
  testWidgets('converts while typing and after a swap', (tester) async {
    await tester.pumpWidget(const StudentToolsApp());
    await tester.enterText(find.byKey(const Key('converter-input')), '100');
    await tester.pump();
    expect(textOf(tester, 'converter-result'), '212');

    await tester.tap(find.byTooltip('Swap units'));
    await tester.pump();
    expect(textOf(tester, 'converter-result'), '37.7778');
  });

  testWidgets('shows errors instead of crashing on bad input', (tester) async {
    await tester.pumpWidget(const StudentToolsApp());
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

  testWidgets('adds and removes courses', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'csc 307', '3');
    expect(textOf(tester, 'gpa-value'), '5.00');

    await addCourse(tester, 'GST 301', '1', grade: 'C (3)');
    expect(textOf(tester, 'gpa-value'), '4.50');

    await tapVisible(tester, find.byTooltip('Remove GST 301'));
    expect(textOf(tester, 'gpa-value'), '5.00');
    expect(find.byTooltip('Remove CSC 307'), findsOneWidget);
  });

  testWidgets('blocks incomplete or negative courses', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, '', '-3');
    expect(find.text('Enter a course'), findsOneWidget);
    expect(find.text('Use 1 to 12'), findsOneWidget);
    expect(textOf(tester, 'gpa-value'), '0.00');
  });

  testWidgets('includes a previous CGPA', (tester) async {
    await openCgpaTab(tester);
    await addCourse(tester, 'CSC 307', '3');
    await tapVisible(tester, find.text('Include previous CGPA'));
    await tester.enterText(find.byKey(const Key('previous-cgpa')), '3');
    await tester.enterText(find.byKey(const Key('previous-units')), '3');
    await tester.pumpAndSettle();
    expect(textOf(tester, 'gpa-value'), '4.00');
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
