import 'package:intl/intl.dart';

import '../money/money.dart';

/// Sri Lankan Rupee currency formatting helpers.
abstract final class CurrencyFormatter {
  static final NumberFormat _wholeFormatter = NumberFormat('#,##0', 'en_US');

  /// Formats [Money] as `LKR #,##0` (or `LKR #,##0.00` when [includeCents] is true).
  static String formatLkr(Money amount, {bool includeCents = false}) {
    final isNeg = amount.isNegative;
    final absMinor = amount.minorUnits.abs();
    final major = absMinor ~/ BigInt.from(100);
    final cents = (absMinor % BigInt.from(100)).toInt();
    final prefix = isNeg
        ? '-${amount.currencyCode} '
        : '${amount.currencyCode} ';

    final formattedMajor = _formatBigIntWithCommas(major);
    if (!includeCents && cents == 0) {
      return '$prefix$formattedMajor';
    }
    if (!includeCents) {
      // Round display to nearest major unit only when cents are hidden.
      final roundedMajor = cents >= 50 ? major + BigInt.one : major;
      return '$prefix${_formatBigIntWithCommas(roundedMajor)}';
    }
    return '$prefix$formattedMajor.${cents.toString().padLeft(2, '0')}';
  }

  /// Formats [Money] concisely for KPI tiles (`LKR XX.XXM`, `LKR XX.XK`).
  static String formatLkrCompact(Money amount) {
    final majorDouble = amount.toDisplayMajorDouble();
    final absMajor = majorDouble.abs();
    final sign = majorDouble < 0 ? '-' : '';
    if (absMajor >= 1000000) {
      return '$sign${amount.currencyCode} ${(absMajor / 1000000).toStringAsFixed(2)}M';
    }
    if (absMajor >= 1000) {
      return '$sign${amount.currencyCode} ${(absMajor / 1000).toStringAsFixed(1)}K';
    }
    return '$sign${amount.currencyCode} ${_wholeFormatter.format(absMajor.round())}';
  }

  static String _formatBigIntWithCommas(BigInt value) {
    final raw = value.toString();
    if (raw.length <= 3) return raw;
    final buffer = StringBuffer();
    var count = 0;
    for (var i = raw.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(raw[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join();
  }
}

/// Standardized date/time formatters (`dd MMM yyyy`, etc.).
abstract final class DateFormatter {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy · hh:mm a');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM');

  static String formatDate(DateTime date) => _dateFormat.format(date.toLocal());

  static String formatDateTime(DateTime date) =>
      _dateTimeFormat.format(date.toLocal());

  static String formatShortDate(DateTime date) =>
      _shortDateFormat.format(date.toLocal());
}
