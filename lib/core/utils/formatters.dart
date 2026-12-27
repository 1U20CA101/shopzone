import '../constants/app_constants.dart';

/// Presentation-ready formatting helpers shared across features.
abstract final class AppFormatters {
  /// Formats [amount] as currency, e.g. `$1,299.00`.
  static String currency(
    num amount, {
    String symbol = AppConstants.currencySymbol,
  }) {
    final bool isNegative = amount < 0;
    final String fixed = amount.abs().toStringAsFixed(2);
    final int separatorIndex = fixed.indexOf('.');
    final String whole = fixed.substring(0, separatorIndex);
    final String fraction = fixed.substring(separatorIndex + 1);

    final StringBuffer grouped = StringBuffer();
    for (int i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) {
        grouped.write(',');
      }
      grouped.write(whole[i]);
    }

    final String sign = isNegative ? '-' : '';
    return '$sign$symbol$grouped.$fraction';
  }

  /// Formats large counts compactly, e.g. `1.2K`, `3M`, `845`.
  static String compactCount(int value) {
    final int magnitude = value.abs();
    if (magnitude >= 1000000) {
      return '${_trimZero(value / 1000000)}M';
    }
    if (magnitude >= 1000) {
      return '${_trimZero(value / 1000)}K';
    }
    return value.toString();
  }

  /// Returns the discount percentage between [originalPrice] and [price],
  /// e.g. `28%`. Returns `0%` when there is no real discount.
  static String discountPercent(num price, num originalPrice) {
    if (originalPrice <= 0 || price >= originalPrice) return '0%';
    final int percent = ((originalPrice - price) / originalPrice * 100).round();
    return '$percent%';
  }

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats [date] in a readable US style, e.g. `Apr 12, 2025`.
  static String date(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String _trimZero(double value) {
    final String fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }
}
