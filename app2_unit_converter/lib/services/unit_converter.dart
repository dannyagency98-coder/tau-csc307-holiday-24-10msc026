import '../models/unit_category.dart';

abstract final class UnitConverter {
  static double convert(
    double value,
    MeasurementUnit from,
    MeasurementUnit to,
  ) {
    if (identical(from, to)) return value;
    return to.fromBase(from.toBase(value));
  }

  static String plain(double value) {
    return value.toString().replaceFirst(RegExp(r'\.0$'), '');
  }

  static String format(double value) {
    if (value == 0) return '0';
    final magnitude = value.abs();
    if (magnitude >= 1e12 || magnitude < 1e-4) {
      return value.toStringAsExponential(4);
    }
    final fixed = value.toStringAsFixed(magnitude < 1 ? 6 : 4);
    final trimmed = fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return trimmed == '-0' ? '0' : _groupThousands(trimmed);
  }

  static String _groupThousands(String number) {
    final parts = number.split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]},',
    );
    return parts.join('.');
  }
}
