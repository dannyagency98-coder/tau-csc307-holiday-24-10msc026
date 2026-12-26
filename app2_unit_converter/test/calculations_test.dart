import 'package:app2_unit_converter/models/academic_record.dart';
import 'package:app2_unit_converter/models/course.dart';
import 'package:app2_unit_converter/models/target_plan.dart';
import 'package:app2_unit_converter/models/unit_category.dart';
import 'package:app2_unit_converter/services/gpa_calculator.dart';
import 'package:app2_unit_converter/services/unit_converter.dart';
import 'package:app2_unit_converter/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

MeasurementUnit unit(UnitCategory category, String symbol) {
  return category.units.firstWhere((unit) => unit.symbol == symbol);
}

double convert(UnitCategory category, double value, String from, String to) {
  return UnitConverter.convert(value, unit(category, from), unit(category, to));
}

void main() {
  group('UnitConverter', () {
    test('converts temperature', () {
      const category = UnitCategory.temperature;
      expect(convert(category, 100, '°C', '°F'), closeTo(212, 1e-9));
      expect(convert(category, -40, '°F', '°C'), closeTo(-40, 1e-9));
      expect(convert(category, 0, '°C', 'K'), closeTo(273.15, 1e-9));
    });

    test('converts length', () {
      const category = UnitCategory.length;
      expect(convert(category, 1, 'm', 'ft'), closeTo(3.28084, 1e-5));
      expect(convert(category, 2.5, 'm', 'cm'), closeTo(250, 1e-9));
      expect(convert(category, 12, 'in', 'ft'), closeTo(1, 1e-9));
    });

    test('converts weight', () {
      const category = UnitCategory.weight;
      expect(convert(category, 1, 'kg', 'lb'), closeTo(2.20462, 1e-5));
      expect(convert(category, 16, 'oz', 'lb'), closeTo(1, 1e-9));
    });

    test('every unit survives a round trip', () {
      for (final category in UnitCategory.values) {
        for (final from in category.units) {
          for (final to in category.units) {
            final there = UnitConverter.convert(42, from, to);
            expect(UnitConverter.convert(there, to, from), closeTo(42, 1e-6));
          }
        }
      }
    });

    test('formats results for reading', () {
      expect(UnitConverter.format(212), '212');
      expect(UnitConverter.format(3.280839895), '3.2808');
      expect(UnitConverter.format(1234567.5), '1,234,567.5');
      expect(UnitConverter.format(-0.00000001), '-1.0000e-8');
      expect(UnitConverter.format(0), '0');
    });
  });

  group('GpaCalculator', () {
    const courses = [
      Course(id: '1', code: 'CSC 307', units: 3, grade: Grade.a),
      Course(id: '2', code: 'CSC 301', units: 3, grade: Grade.b),
      Course(id: '3', code: 'GST 301', units: 2, grade: Grade.c),
    ];

    test('weights grades by credit units', () {
      expect(GpaCalculator.totalUnits(courses), 8);
      expect(GpaCalculator.totalPoints(courses), 33);
      expect(GpaCalculator.gpa(courses), 4.125);
    });

    test('returns zero without courses', () {
      expect(GpaCalculator.gpa(const []), 0);
    });

    test('combines a previous record into the CGPA', () {
      const previous = AcademicRecord(cgpa: 3.5, units: 8);
      expect(GpaCalculator.cgpa(courses, previous), 3.8125);
    });

    test('maps values to a class of degree', () {
      expect(GpaCalculator.classOfDegree(4.5), 'First Class');
      expect(GpaCalculator.classOfDegree(4.49), 'Second Class Upper');
      expect(GpaCalculator.classOfDegree(2.4), 'Second Class Lower');
      expect(GpaCalculator.classOfDegree(1.5), 'Third Class');
      expect(GpaCalculator.classOfDegree(1), 'Pass');
      expect(GpaCalculator.classOfDegree(0.5), 'Fail');
    });
  });

  group('Validators', () {
    String? length(String input) => Validators.measurement(
      input,
      UnitCategory.length,
      UnitCategory.length.units.first,
    );

    test('rejects bad measurements', () {
      expect(length(''), isNotNull);
      expect(length('abc'), isNotNull);
      expect(length('NaN'), isNotNull);
      expect(length('Infinity'), isNotNull);
      expect(length('-1'), 'Length cannot be negative');
      expect(length('1,500.5'), isNull);
    });

    test('allows negative temperatures down to absolute zero', () {
      const category = UnitCategory.temperature;
      final celsius = category.units.first;
      expect(Validators.measurement('-273.15', category, celsius), isNull);
      expect(Validators.measurement('-274', category, celsius), isNotNull);
    });

    test('checks scores and turns them into grades', () {
      expect(Validators.score(''), isNull);
      expect(Validators.score('70'), isNull);
      for (final bad in ['-1', '101', '55.5', 'abc']) {
        expect(Validators.score(bad), isNotNull);
      }
      for (final (score, grade) in [
        (100, Grade.a),
        (70, Grade.a),
        (69, Grade.b),
        (60, Grade.b),
        (59, Grade.c),
        (50, Grade.c),
        (49, Grade.d),
        (45, Grade.d),
        (44, Grade.e),
        (40, Grade.e),
        (39, Grade.f),
        (0, Grade.f),
        (-5, Grade.f),
      ]) {
        expect(Grade.fromScore(score), grade, reason: '$score');
      }
    });

    test('rejects bad course units', () {
      for (final input in ['', '-3', '0', '2.5', 'three', '99']) {
        expect(Validators.courseUnits(input), isNotNull, reason: input);
      }
      expect(Validators.courseUnits('3'), isNull);
    });
  });

  group('target planner', () {
    const courses = [
      Course(id: 'a', code: 'CSC 307', units: 3, grade: Grade.b),
    ];

    test('works out the GPA needed for a target', () {
      const plan = TargetPlan(cgpa: 4.5, unitsLeft: 6);
      expect(GpaCalculator.requiredGpa(courses, null, plan), 4.75);
    });

    test('includes earlier semesters', () {
      const previous = AcademicRecord(cgpa: 5, units: 3);
      const plan = TargetPlan(cgpa: 4.5, unitsLeft: 6);
      expect(GpaCalculator.requiredGpa(courses, previous, plan), 4.5);
    });

    test('goes above five when the target is out of reach', () {
      const plan = TargetPlan(cgpa: 5, unitsLeft: 3);
      expect(
        GpaCalculator.requiredGpa(courses, null, plan),
        greaterThan(GpaCalculator.maxPoint),
      );
    });

    test('rounds up so the target is really met', () {
      expect(GpaCalculator.roundUp(4.751), 4.76);
      expect(GpaCalculator.roundUp(4.75), 4.75);
    });
  });

  test('rejects numbers that are too large', () {
    const length = UnitCategory.length;
    expect(Validators.measurement('1e308', length, length.units[3]), isNotNull);
    expect(Validators.previousUnits('400'), isNull);
    expect(Validators.previousUnits('401'), isNotNull);
  });
}
