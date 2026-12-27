import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Small badge used for discounts and deal labels.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.dealRed,
    this.foregroundColor = Colors.white,
  });

  /// Badge copy, e.g. `-28%` or `Today's deal`.
  final String label;

  /// Fill colour of the badge.
  final Color backgroundColor;

  /// Colour of the badge text.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.xsAll,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.badge.copyWith(color: foregroundColor),
      ),
    );
  }
}
