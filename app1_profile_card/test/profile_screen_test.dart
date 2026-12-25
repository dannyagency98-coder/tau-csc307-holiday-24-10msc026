import 'package:app1_profile_card/app.dart';
import 'package:app1_profile_card/data/student_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the student details', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());

    expect(find.text(currentStudent.fullName), findsOneWidget);
    expect(find.text(currentStudent.matricNumber), findsOneWidget);
    expect(find.text(currentStudent.department), findsOneWidget);
    expect(find.text(currentStudent.level), findsOneWidget);
    expect(find.text(currentStudent.email), findsOneWidget);
  });

  testWidgets('switch toggles between light and dark mode', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    expect(brightness(), Brightness.light);
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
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

      await tester.pumpWidget(const ProfileCardApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
