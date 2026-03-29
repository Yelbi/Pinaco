import 'package:intl/intl.dart';

class PinacoDateUtils {
  PinacoDateUtils._();

  static String formatSectionHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Hoy';
    if (dateOnly == today.subtract(const Duration(days: 1))) return 'Ayer';
    if (now.year == date.year) {
      return DateFormat('d \'de\' MMMM', 'es').format(date);
    }
    return DateFormat('d \'de\' MMMM \'de\' y', 'es').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('d MMM y, HH:mm', 'es').format(date);
  }

  static String formatDate(DateTime date) {
    return DateFormat('d MMM y', 'es').format(date);
  }
}
