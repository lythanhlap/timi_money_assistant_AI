import 'package:intl/intl.dart';

class DateTimeHelper {
  DateTimeHelper._();

  static DateTime? tryParse(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static String formatTransactionDateTime(String? value) {
    final dt = tryParse(value);
    if (dt == null) return value ?? '--';

    return DateFormat('dd/MM/yyyy • HH:mm').format(dt);
  }

  static String formatDateOnly(DateTime value) {
    return DateFormat('dd/MM/yyyy').format(value);
  }

  static String formatTimeOnly(DateTime value) {
    return DateFormat('HH:mm').format(value);
  }

  static String toBackendDateTime(DateTime value) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(value);
  }

  static bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDate(date, now);
  }

  static bool isYesterday(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return isSameDate(date, yesterday);
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    final weekday = startOfToday.weekday;
    final startOfWeek = startOfToday.subtract(Duration(days: weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    return date.isAfter(startOfWeek.subtract(const Duration(milliseconds: 1))) &&
        date.isBefore(endOfWeek);
  }

  static String transactionGroupLabel(DateTime? date) {
    if (date == null) return 'older';

    if (isToday(date)) return 'today';
    if (isYesterday(date)) return 'yesterday';
    if (isThisWeek(date)) return 'thisWeek';
    return 'older';
  }
}