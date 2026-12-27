import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import 'discount_badge.dart';

/// Display size for [PriceTag].
enum PriceTagSize {
  /// Compact price used on product cards and cart rows.
  small,

  /// Default price used in summaries and lists.
  medium,

  /// Prominent price used on the product details page.
  large,
}

/// Formatted price block with optional strike-through original price and
/// discount badge.
///
/// The block wraps naturally on narrow product cards. A discount badge is only
/// shown when [originalPrice] is genuinely higher than [price].
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.size = PriceTagSize.medium,
    this.showDiscountBadge = true,
    this.showSavings = false,
    this.onDark = false,
  });

  /// Current selling price.
  final double price;

  /// List price before discount, if any.
  final double? originalPrice;

  /// Visual size of the price typography.
  final PriceTagSize size;

  /// Whether to append a `-N%` badge when there is a discount.
  final bool showDiscountBadge;

  /// Whether to show the absolute amount saved beneath the price.
  final bool showSavings;

  /// Adjusts colours for dark surfaces such as deal banners.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final double? original = originalPrice;
    final bool hasDiscount = original != null && original > price;
    final String currentText = AppFormatters.currency(price);

    final TextStyle currentStyle = switch (size) {
      PriceTagSize.small => AppTypography.priceSmall,
      PriceTagSize.medium => AppTypography.priceMedium,
      PriceTagSize.large => AppTypography.priceLarge,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              currentText,
              style: currentStyle.copyWith(
                color: onDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            if (hasDiscount) ...[
              Text(
                AppFormatters.currency(original),
                semanticsLabel:
                    'Original price ${AppFormatters.currency(original)}',
                style: AppTypography.priceStrike.copyWith(
                  fontSize: size == PriceTagSize.large ? 15 : 13,
                  color: onDark ? Colors.white70 : AppColors.textSecondary,
                  decorationColor: onDark
                      ? Colors.white70
                      : AppColors.textSecondary,
                ),
              ),
              if (showDiscountBadge)
                DiscountBadge(
                  label: '-${AppFormatters.discountPercent(price, original)}',
                ),
            ],
          ],
        ),
        if (showSavings && hasDiscount)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              'You save ${AppFormatters.currency(original - price)}',
              style: AppTypography.caption.copyWith(
                color: onDark ? AppColors.accentYellow : AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
