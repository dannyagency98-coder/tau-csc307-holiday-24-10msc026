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

  static String formula(
    MeasurementUnit from,
    MeasurementUnit to, {
    int decimals = 4,
  }) {
    final offset = convert(0, from, to);
    final ratio = convert(1, from, to) - offset;
    final ratioText = format(ratio, decimals: decimals);
    if (offset.abs() < 1e-9) {
      return '1 ${from.symbol} = $ratioText ${to.symbol}';
    }
    final scale = ratioText == '1' ? '' : ' × $ratioText';
    final sign = offset < 0 ? '−' : '+';
    final offsetText = format(offset.abs(), decimals: decimals);
    return '${to.symbol} = ${from.symbol}$scale $sign $offsetText';
  }

  static String format(double value, {int decimals = 4}) {
    if (value == 0) return '0';
    final magnitude = value.abs();
    if (magnitude >= 1e12 || magnitude < 1e-4) {
      return value.toStringAsExponential(4);
    }
    final fixed = value.toStringAsFixed(
      magnitude < 1 ? decimals + 2 : decimals,
    );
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
