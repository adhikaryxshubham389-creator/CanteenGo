import 'package:intl/intl.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

/// Utility class for currency formatting
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats a price value to Nepalese Rupees format
  static String format(double price) {
    return '${AppConstants.currencySymbol} ${price.toStringAsFixed(0)}';
  }

  /// Formats a price value with decimal places
  static String formatWithDecimals(double price) {
    return '${AppConstants.currencySymbol} ${price.toStringAsFixed(2)}';
  }
}

/// Utility class for date formatting
class DateFormatter {
  DateFormatter._();

  /// Formats a DateTime to a readable string
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, yyyy \u2022 h:mm a').format(dateTime);
  }

  /// Formats a DateTime to a short date string
  static String formatDate(DateTime dateTime) {
    return DateFormat('MMM d, yyyy').format(dateTime);
  }

  /// Formats a DateTime to a time string
  static String formatTime(DateTime dateTime) {
    return DateFormat('h:mm a').format(dateTime);
  }
}
