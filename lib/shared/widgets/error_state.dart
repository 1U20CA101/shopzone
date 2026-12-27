import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/shopzone_button.dart';

/// Friendly recovery panel shown when a catalog or account request fails.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.compact = false,
  });

  /// Short headline describing what went wrong.
  final String title;

  /// Optional supporting detail.
  final String? message;

  /// Retry handler. The button is hidden when this is `null`.
  final VoidCallback? onRetry;

  /// Label for the retry button.
  final String retryLabel;

  /// Renders a tighter layout for inline sections.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final String? supporting = message;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 40 : 52,
            height: compact ? 40 : 52,
            decoration: const BoxDecoration(
              color: AppColors.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wifi_tethering_error_rounded,
              size: compact ? 22 : 28,
              color: AppColors.error,
            ),
          ),
          SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: compact
                ? AppTypography.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  )
                : Theme.of(context).textTheme.titleMedium,
          ),
          if (supporting != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              supporting,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(fontSize: 13),
            ),
          ],
          if (onRetry != null) ...[
            SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
            ShopZoneButton(
              label: retryLabel,
              variant: ShopZoneButtonVariant.outline,
              leadingIcon: Icons.refresh_rounded,
              dense: compact,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
