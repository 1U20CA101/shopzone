import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../shared/widgets/price_tag.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/presentation/widgets/product_card.dart'
    show iconForCategory;
import '../../../catalog/presentation/widgets/product_image.dart';
import '../../../wishlist/presentation/wishlist_actions.dart';
import '../../domain/models/cart_line.dart';
import '../cart_actions.dart';
import '../providers/cart_providers.dart';

/// One cart line with product summary, quantity controls and secondary
/// actions ("Delete" with undo and "Save for later" that moves the item to the
/// wishlist).
///
/// The row switches between a compact stacked layout on phones and a wider
/// three-column layout on tablets and desktops.
class CartItemTile extends ConsumerWidget {
  const CartItemTile({super.key, required this.entry});

  /// Cart line resolved with its current product data.
  final CartEntry entry;

  int _liveQuantity(WidgetRef ref, String productId, int fallback) {
    final List<CartLine> lines = ref.watch(cartControllerProvider);
    for (final CartLine line in lines) {
      if (line.productId == productId) return line.quantity;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Product product = entry.product;
    final int quantity = _liveQuantity(ref, product.id, entry.quantity);
    final int maxQuantity = product.maxOrderQuantity;
    final double lineTotal = product.price * quantity;

    final Widget brand = Text(
      product.brand.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.4,
        color: AppColors.textSecondary,
      ),
    );

    final Widget title = HoverTappable(
      onTap: () => context.push(AppRoutes.productDetails(product.id)),
      hoverColor: const Color(0x0A007185),
      borderRadius: AppRadius.xsAll,
      semanticLabel: 'View ${product.title}',
      child: Text(
        product.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.inter(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          height: 1.38,
          color: AppColors.link,
        ),
      ),
    );

    final Widget priceTag = PriceTag(
      price: product.price,
      originalPrice: product.listPrice,
      size: PriceTagSize.small,
      showDiscountBadge: false,
    );

    final Widget quantityStepper = QuantityStepper(
      value: quantity,
      min: 1,
      max: maxQuantity > 0 ? maxQuantity : quantity,
      decreaseButtonKey: ValueKey<String>('cart-decrease-${product.id}'),
      increaseButtonKey: ValueKey<String>('cart-increase-${product.id}'),
      valueKey: ValueKey<String>('cart-qty-${product.id}'),
      onChanged: (int value) => ref
          .read(cartControllerProvider.notifier)
          .setQuantity(product.id, value, maxQuantity: maxQuantity),
    );

    final Widget actions = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        quantityStepper,
        TextButton(
          key: ValueKey<String>('cart-delete-${product.id}'),
          onPressed: () =>
              removeCartItem(ref: ref, context: context, entry: entry),
          style: _linkButtonStyle(AppColors.link),
          child: const Text('Delete'),
        ),
        TextButton(
          key: ValueKey<String>('cart-save-${product.id}'),
          onPressed: () => moveCartItemToWishlist(
            ref: ref,
            context: context,
            product: product,
          ),
          style: _linkButtonStyle(AppColors.link),
          child: const Text('Save for later'),
        ),
      ],
    );

    final Widget lineTotalBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'Item total',
          textAlign: TextAlign.right,
          style: AppTypography.caption.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 2),
        Text(
          AppFormatters.currency(lineTotal),
          textAlign: TextAlign.right,
          style: AppTypography.priceSmall,
        ),
      ],
    );

    return Container(
      key: ValueKey<String>('cart-item-${product.id}'),
      color: AppColors.surface,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < 620;
          final double imageSize = compact ? 88 : 112;
          final Widget image = _CartItemImage(
            product: product,
            size: imageSize,
          );

          if (compact) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      image,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            brand,
                            const SizedBox(height: 4),
                            title,
                            const SizedBox(height: 6),
                            _CartStockStatus(product: product),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: <Widget>[
                                priceTag,
                                if (quantity > 1)
                                  Text(
                                    'Total ${AppFormatters.currency(lineTotal)}',
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  actions,
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                image,
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      brand,
                      const SizedBox(height: 4),
                      title,
                      const SizedBox(height: 6),
                      _CartStockStatus(product: product),
                      const SizedBox(height: 10),
                      priceTag,
                      const SizedBox(height: 10),
                      actions,
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                SizedBox(width: 120, child: lineTotalBlock),
              ],
            ),
          );
        },
      ),
    );
  }

  ButtonStyle _linkButtonStyle(Color foreground) {
    return TextButton.styleFrom(
      foregroundColor: foreground,
      textStyle: AppTypography.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      minimumSize: const Size(0, 36),
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _CartItemImage extends StatelessWidget {
  const _CartItemImage({required this.product, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(AppRoutes.productDetails(product.id)),
          mouseCursor: SystemMouseCursors.click,
          child: ProductImage(
            url: product.imageUrl,
            seed: product.id,
            icon: iconForCategory(product.categoryId),
            semanticLabel: product.title,
          ),
        ),
      ),
    );
  }
}

class _CartStockStatus extends StatelessWidget {
  const _CartStockStatus({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (!product.inStock) {
      return Text(
        'Currently unavailable',
        style: AppTypography.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: AppColors.error,
        ),
      );
    }
    if (product.isLowStock) {
      return Text(
        'Only ${product.stock} left in stock',
        style: AppTypography.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: AppColors.error,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(
          Icons.check_circle_rounded,
          size: 15,
          color: AppColors.success,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'In stock',
          style: AppTypography.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            height: 1.3,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}
