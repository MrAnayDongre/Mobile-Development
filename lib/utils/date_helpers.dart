import 'package:intl/intl.dart';

class DateHelpers {
  static final _displayFormat = DateFormat('MMM d, yyyy');
  static final _shortFormat = DateFormat('MMM d');

  static String formatDate(DateTime date) => _displayFormat.format(date);

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      return '${_shortFormat.format(start)} – ${end.day}, ${end.year}';
    }
    return '${_displayFormat.format(start)} – ${_displayFormat.format(end)}';
  }

  static int tripDurationDays(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }

  static String relativeLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff > 1 && diff <= 7) return 'In $diff days';
    if (diff < 0) return 'Past trip';
    return formatDate(date);
  }
}
