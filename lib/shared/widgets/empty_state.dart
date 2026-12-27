import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/shopzone_button.dart';

/// Friendly empty-state panel with a clear next step.
///
/// Used for empty carts, wishlists, search results and order lists so every
/// blank screen still explains what happened and what to do next.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  /// Illustration icon shown in the tinted circle.
  final IconData icon;

  /// Short headline.
  final String title;

  /// Explanatory copy.
  final String message;

  /// Primary action label.
  final String? actionLabel;

  /// Primary action handler.
  final VoidCallback? onAction;

  /// Optional secondary action label.
  final String? secondaryActionLabel;

  /// Secondary action handler.
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final String? primary = actionLabel;
    final String? secondary = secondaryActionLabel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: AppColors.accentText),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodySecondary.copyWith(fontSize: 14),
            ),
          ),
          if (primary != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.xl),
            ShopZoneButton(
              label: primary,
              onPressed: onAction,
              variant: ShopZoneButtonVariant.primary,
            ),
          ],
          if (secondary != null && onSecondaryAction != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ShopZoneButton(
              label: secondary,
              onPressed: onSecondaryAction,
              variant: ShopZoneButtonVariant.text,
            ),
          ],
        ],
      ),
    );
  }
}
