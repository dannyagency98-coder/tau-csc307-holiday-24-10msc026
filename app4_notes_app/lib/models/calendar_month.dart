class CalendarMonth {
  const CalendarMonth(this.year, this.month);

  CalendarMonth.of(DateTime date) : this(date.year, date.month);

  final int year;
  final int month;

  DateTime get firstDay => DateTime(year, month);

  CalendarMonth shifted(int months) {
    return CalendarMonth.of(DateTime(year, month + months));
  }

  bool contains(DateTime date) => date.year == year && date.month == month;

  List<List<DateTime?>> get weeks {
    final dayCount = DateTime(year, month + 1, 0).day;
    final blanks = firstDay.weekday - 1;
    final weekCount = ((blanks + dayCount) / 7).ceil();
    return [
      for (var week = 0; week < weekCount; week++)
        [
          for (var weekday = 0; weekday < 7; weekday++)
            _dayAt(week * 7 + weekday - blanks + 1, dayCount),
        ],
    ];
  }

  DateTime? _dayAt(int day, int dayCount) {
    return day < 1 || day > dayCount ? null : DateTime(year, month, day);
  }
}
