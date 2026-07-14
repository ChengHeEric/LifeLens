import 'package:intl/intl.dart';

class DateFormatUtil {
  DateFormatUtil._();

  static final _yearFormat = DateFormat('yyyy');
  static final _monthFormat = DateFormat('MMM yyyy');
  static final _dayFormat = DateFormat('MMM d, yyyy');
  static final _fullFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
  static final _timeFormat = DateFormat('HH:mm');
  static final _shortMonthFormat = DateFormat('MMM');
  static final _weekdayFormat = DateFormat('EEEE');

  static String year(DateTime date) => _yearFormat.format(date);
  static String month(DateTime date) => _monthFormat.format(date);
  static String day(DateTime date) => _dayFormat.format(date);
  static String full(DateTime date) => _fullFormat.format(date);
  static String time(DateTime date) => _timeFormat.format(date);
  static String shortMonth(DateTime date) => _shortMonthFormat.format(date);
  static String weekday(DateTime date) => _weekdayFormat.format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static int daysBetween(DateTime a, DateTime b) =>
      b.difference(a).inDays.abs();

  static int hoursBetween(DateTime a, DateTime b) =>
      b.difference(a).inHours.abs();

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime startOfYear(DateTime date) =>
      DateTime(date.year, 1, 1);

  static List<DateTime> getDaysInMonth(DateTime date) {
    final last = DateTime(date.year, date.month + 1, 0);
    return List.generate(last.day, (i) => DateTime(date.year, date.month, i + 1));
  }

  static int getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final days = daysBetween(firstDayOfYear, date) + 1;
    return ((days - firstDayOfYear.weekday + 10) / 7).floor();
  }
}
