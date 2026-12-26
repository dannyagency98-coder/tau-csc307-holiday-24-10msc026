import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _whole = NumberFormat('#,##0');
  static final _decimal = NumberFormat('#,##0.00');
  static final _date = DateFormat('EEE, d MMM yyyy');
  static final _shortDate = DateFormat('EEEE, d MMM');
  static final _weekday = DateFormat('E');
  static final _month = DateFormat('MMMM yyyy');
  static final _monthName = DateFormat('MMMM');
  static final _shortMonth = DateFormat('MMM');

  static String money(double amount) {
    final rounded = (amount.abs() * 100).round() / 100;
    final format = rounded == rounded.roundToDouble() ? _whole : _decimal;
    final sign = amount < 0 && rounded > 0 ? '−' : '';
    return '$sign₦${format.format(rounded)}';
  }

  static String input(double amount) {
    return amount.toString().replaceFirst(RegExp(r'\.0$'), '');
  }

  static String date(DateTime date) => _date.format(date);

  static String signedMoney(double amount) {
    return amount > 0 ? '+${money(amount)}' : money(amount);
  }

  static String weekday(DateTime date) => _weekday.format(date);

  static String month(DateTime date) => _month.format(date);

  static String monthName(DateTime date) => _monthName.format(date);

  static String shortMonth(DateTime date) => _shortMonth.format(date);

  static String day(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    if (date == today) return 'Today';
    if (date == DateTime(today.year, today.month, today.day - 1)) {
      return 'Yesterday';
    }
    return date.year == today.year
        ? _shortDate.format(date)
        : _date.format(date);
  }
}
