import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../domain/models/cart_summary.dart';

/// Order summary panel shown beside or beneath the cart items.
///
/// Presents subtotal, savings, delivery and order total from a [CartSummary],
/// encourages the shopper towards free delivery and leads to checkout.
class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({super.key, required this.summary});

  /// Totals derived from the current cart lines.
  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final bool freeShipping = summary.hasFreeShipping;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      key: const ValueKey<String>('cart-summary-card'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          _SummaryRow(
            label: 'Items (${summary.itemCount})',
            value: AppFormatters.currency(summary.subtotal),
            valueKey: const ValueKey<String>('cart-summary-items'),
          ),
          if (summary.savings > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: 'You save',
              value: '-${AppFormatters.currency(summary.savings)}',
              valueKey: const ValueKey<String>('cart-summary-savings'),
              valueColor: AppColors.success,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(
            label: 'Delivery',
            value: freeShipping
                ? 'FREE'
                : AppFormatters.currency(summary.shipping),
            valueKey: const ValueKey<String>('cart-summary-delivery'),
            valueColor: freeShipping ? AppColors.success : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: 'Order total',
            value: AppFormatters.currency(summary.total),
            valueKey: const ValueKey<String>('cart-summary-total'),
            emphasize: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          _DeliveryProgress(summary: summary, reduceMotion: reduceMotion),
          const SizedBox(height: AppSpacing.lg),
          ShopZoneButton(
            key: const ValueKey<String>('cart-checkout'),
            label: 'Proceed to checkout',
            leadingIcon: Icons.lock_outline_rounded,
            fullWidth: true,
            onPressed: () => context.go(AppRoutes.checkout),
          ),
          const SizedBox(height: AppSpacing.sm),
          ShopZoneButton(
            key: const ValueKey<String>('cart-continue'),
            label: 'Continue shopping',
            variant: ShopZoneButtonVariant.text,
            fullWidth: true,
            onPressed: () => context.go(AppRoutes.products),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  'Secure checkout. Free 30-day returns.',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueKey,
    this.emphasize = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: emphasize
                ? AppTypography.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  )
                : AppTypography.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          key: valueKey,
          maxLines: 1,
          style: emphasize
              ? AppTypography.priceMedium
              : AppTypography.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: valueColor ?? AppColors.textPrimary,
                ),
        ),
      ],
    );
  }
}

class _DeliveryProgress extends StatelessWidget {
  const _DeliveryProgress({required this.summary, required this.reduceMotion});

  final CartSummary summary;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    if (summary.hasFreeShipping) {
      return Container(
        key: const ValueKey<String>('cart-free-shipping-qualified'),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF5EA),
          borderRadius: AppRadius.smAll,
          border: Border.all(color: const Color(0xFFCDE8CD)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: AppColors.success,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Your order qualifies for FREE delivery.',
                style: AppTypography.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: AppColors.success,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      key: const ValueKey<String>('cart-free-shipping-progress'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadius.smAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Add ${AppFormatters.currency(summary.amountForFreeShipping)} '
            'more for FREE delivery.',
            style: AppTypography.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: summary.freeShippingProgress),
            duration: reduceMotion ? Duration.zero : AppDurations.medium,
            curve: AppCurves.standard,
            builder: (BuildContext context, double value, Widget? _) {
              return ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white,
                  color: AppColors.accentOrange,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
