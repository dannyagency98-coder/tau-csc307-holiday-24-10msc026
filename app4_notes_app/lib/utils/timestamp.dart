import 'package:intl/intl.dart';

String formatTimestamp(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final yesterday = DateTime(current.year, current.month, current.day - 1);
  final day = DateTime(time.year, time.month, time.day);
  final clock = DateFormat('h:mm a').format(time);

  if (day == today) return 'Today, $clock';
  if (day == yesterday) return 'Yesterday, $clock';
  final pattern = time.year == current.year ? 'd MMM' : 'd MMM yyyy';
  return '${DateFormat(pattern).format(time)}, $clock';
}
