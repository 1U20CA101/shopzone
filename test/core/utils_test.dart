import 'package:flutter_test/flutter_test.dart';
import 'package:shopzone/core/utils/formatters.dart';
import 'package:shopzone/core/utils/responsive.dart';

void main() {
  group('AppFormatters.currency', () {
    test('formats whole amounts with grouping and two decimals', () {
      expect(AppFormatters.currency(1299), '\$1,299.00');
      expect(AppFormatters.currency(999999.5), '\$999,999.50');
    });

    test('formats small and negative amounts', () {
      expect(AppFormatters.currency(0), '\$0.00');
      expect(AppFormatters.currency(7.5), '\$7.50');
      expect(AppFormatters.currency(-12.3), '-\$12.30');
    });

    test('supports a custom currency symbol', () {
      expect(AppFormatters.currency(1499.9, symbol: '₹'), '₹1,499.90');
    });
  });

  group('AppFormatters.compactCount', () {
    test('keeps values below one thousand as-is', () {
      expect(AppFormatters.compactCount(0), '0');
      expect(AppFormatters.compactCount(845), '845');
    });

    test('compacts thousands and millions', () {
      expect(AppFormatters.compactCount(1200), '1.2K');
      expect(AppFormatters.compactCount(12000), '12K');
      expect(AppFormatters.compactCount(1284), '1.3K');
      expect(AppFormatters.compactCount(2500000), '2.5M');
    });
  });

  group('AppFormatters.discountPercent', () {
    test('calculates rounded discount percentages', () {
      expect(AppFormatters.discountPercent(129.99, 179.99), '28%');
      expect(AppFormatters.discountPercent(60, 100), '40%');
    });

    test('returns 0% when there is no genuine discount', () {
      expect(AppFormatters.discountPercent(100, 100), '0%');
      expect(AppFormatters.discountPercent(120, 100), '0%');
      expect(AppFormatters.discountPercent(50, 0), '0%');
    });
  });

  group('Responsive.fromWidth', () {
    test('classifies breakpoints for mobile, tablet, laptop and desktop', () {
      expect(Responsive.fromWidth(390), ScreenSize.mobile);
      expect(Responsive.fromWidth(599.99), ScreenSize.mobile);
      expect(Responsive.fromWidth(600), ScreenSize.tablet);
      expect(Responsive.fromWidth(1023.5), ScreenSize.tablet);
      expect(Responsive.fromWidth(1024), ScreenSize.laptop);
      expect(Responsive.fromWidth(1439), ScreenSize.laptop);
      expect(Responsive.fromWidth(1440), ScreenSize.desktop);
      expect(Responsive.fromWidth(2560), ScreenSize.desktop);
    });
  });
}
