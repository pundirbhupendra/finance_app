import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toFormattedDate() => DateFormat('MMM dd, yyyy').format(this);

  String toShortDate() => DateFormat('dd/MM/yyyy').format(this);

  /// Format date and time as 'MMM dd, yyyy hh:mm a'
  String toFormattedDateTime() =>
      DateFormat('MMM dd, yyyy hh:mm a').format(this);

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  String toRelativeString() {
    if (isToday) {
      return 'Today';
    }
    if (isYesterday) {
      return 'Yesterday';
    }
    return toFormattedDate();
  }
}

extension DoubleExtensions on double {
  /// Format as currency
  String toCurrency({String symbol = '₹'}) {
    final formatter = NumberFormat('#,##,##0.00', 'en_IN');
    return '$symbol${formatter.format(this)}';
  }

  /// Format as compact currency (e.g., ₹1.2K, ₹3.5M)
  String toCompactCurrency({String symbol = '₹'}) {
    final formatter = NumberFormat.compact();
    return '$symbol${formatter.format(this)}';
  }
}

/// Extension methods for String
extension StringExtensions on String {
  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) {
      return this;
    }
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is empty or null
  bool get isNullOrEmpty => trim().isEmpty;
}

/// Extension methods for List
extension ListExtensions<T> on List<T> {
  /// Group list by a key
  Map<K, List<T>> groupBy<K>(K Function(T) keyFunction) {
    final map = <K, List<T>>{};
    for (final element in this) {
      final key = keyFunction(element);
      map.putIfAbsent(key, () => []).add(element);
    }
    return map;
  }
}
