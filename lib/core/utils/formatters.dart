import 'package:intl/intl.dart';

/// Shared formatting utilities for dates, numbers, and INR currency.
class Formatters {
  const Formatters._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _compactNumber = NumberFormat('#,##,###', 'en_IN');

  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _monthDay = DateFormat('dd MMM');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy • hh:mm a');
  static final DateFormat _timeOnly = DateFormat('hh:mm a');

  static String currency(int amount) => _inrFormat.format(amount);

  static String compactCurrency(int amount) {
    if (amount >= 100000) {
      final lakhs = amount / 100000;
      return '₹${lakhs.toStringAsFixed(lakhs % 1 == 0 ? 0 : 2)}L';
    }
    if (amount >= 1000) {
      final thousands = amount / 1000;
      return '₹${thousands.toStringAsFixed(thousands % 1 == 0 ? 0 : 1)}k';
    }
    return _inrFormat.format(amount);
  }

  static String number(int value) => _compactNumber.format(value);

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String monthDay(DateTime date) => _monthDay.format(date);

  static String dateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return _shortDate.format(start);
    }
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}–${_shortDate.format(end)}';
    }
    return '${_monthDay.format(start)} – ${_shortDate.format(end)}';
  }

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String timeOnly(DateTime date) => _timeOnly.format(date);

  static String relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return _shortDate.format(date);
  }
}
