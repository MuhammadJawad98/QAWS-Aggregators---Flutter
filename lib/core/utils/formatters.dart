import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _amount = NumberFormat('#,##0.00');

  static String amount(double value) => _amount.format(value);

  static String currency(double value) => '${amount(value)} Saudi riyals';

  static String orderId(String id) => id.startsWith('#') ? id : '#$id';

  static String dateTime(DateTime value) {
    final local = value.toLocal();
    final date = DateFormat('d MMM yyyy').format(local);
    final time = DateFormat('h:mm a').format(local).toLowerCase();
    return '$date, $time';
  }

  static String date(DateTime value) {
    return DateFormat('d MMM yyyy').format(value);
  }

  static String relativeDate(DateTime value, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final local = value.toLocal();
    final today = DateTime(current.year, current.month, current.day);
    final date = DateTime(local.year, local.month, local.day);
    final time = DateFormat('h:mm a').format(local);

    if (date == today) return 'Today, $time';
    if (date == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $time';
    }
    return '${DateFormat('d MMM').format(local)}, $time';
  }

  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
