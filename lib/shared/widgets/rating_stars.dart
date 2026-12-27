import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/utils/formatters.dart';

/// Five-star rating display with fractional star fills.
///
/// Optionally shows the numeric rating and review count. The rendered value is
/// clamped to the 0–5 range so bad data can never break the layout.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.reviewCount,
    this.showValue = false,
    this.onDark = false,
  });

  /// Average rating between 0.0 and 5.0.
  final double rating;

  /// Size of each star icon.
  final double size;

  /// Number of customer reviews, shown in parentheses when provided.
  final int? reviewCount;

  /// Whether to show the numeric rating next to the stars.
  final bool showValue;

  /// Adjusts label colours for dark surfaces.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final double clamped = rating.clamp(0.0, 5.0);
    final int? count = reviewCount;
    final String formatted = AppFormatters.compactCount(count ?? 0);

    final Widget stars = Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (int index) {
        final double fill = (clamped - index).clamp(0.0, 1.0);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Icon(
                Icons.star_rounded,
                size: size,
                color: onDark ? Colors.white24 : AppColors.starEmpty,
              ),
              ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: fill,
                  child: Icon(
                    Icons.star_rounded,
                    size: size,
                    color: AppColors.star,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );

    final String semanticLabel = count == null
        ? 'Rated ${clamped.toStringAsFixed(1)} out of 5'
        : 'Rated ${clamped.toStringAsFixed(1)} out of 5 from $count reviews';

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          stars,
          if (showValue) ...[
            const SizedBox(width: 6),
            Text(
              clamped.toStringAsFixed(1),
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: onDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(
              '($formatted)',
              style: AppTypography.caption.copyWith(
                color: onDark ? Colors.white70 : AppColors.link,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
