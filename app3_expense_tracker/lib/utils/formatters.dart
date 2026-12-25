import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _whole = NumberFormat('#,##0');
  static final _decimal = NumberFormat('#,##0.00');
  static final _date = DateFormat('EEE, d MMM yyyy');
  static final _shortDate = DateFormat('d MMM');

  static String money(double amount) {
    final rounded = (amount.abs() * 100).round() / 100;
    final format = rounded == rounded.roundToDouble() ? _whole : _decimal;
    final sign = amount < 0 && rounded > 0 ? '−' : '';
    return '$sign₦${format.format(rounded)}';
  }

  static String date(DateTime date) => _date.format(date);

  static String shortDate(DateTime date) => _shortDate.format(date);
}
