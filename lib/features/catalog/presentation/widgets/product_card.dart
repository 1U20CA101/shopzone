import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/discount_badge.dart';
import '../../../../shared/widgets/price_tag.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../wishlist/presentation/providers/wishlist_providers.dart';
import '../../../wishlist/presentation/wishlist_actions.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import 'product_image.dart';

/// Resolves the illustration icon used for a product's department.
IconData iconForCategory(
  String categoryId, {
  List<ProductCategory>? categories,
}) {
  if (categories != null) {
    for (final ProductCategory category in categories) {
      if (category.id == categoryId) return category.icon;
    }
  }
  return navDepartmentById(categoryId)?.icon ?? Icons.shopping_bag_outlined;
}

/// Storefront product card used on the home page, listing pages, search
/// results and related-product rails.
///
/// The whole card opens the product details page. Wishlist and add-to-cart
/// controls are wired to the persisted controllers, so every affordance on the
/// card performs a real action. The card reserves fixed heights for its text
/// rows so every card in a row lines up regardless of title length.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({super.key, required this.product});

  /// Product displayed by the card.
  final Product product;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _hovered = false;

  Product get _product => widget.product;

  void _openDetails() {
    if (_product.id.isEmpty) return;
    context.push(AppRoutes.productDetails(_product.id));
  }

  void _addToCart() {
    addProductToCart(ref: ref, context: context, product: _product);
  }

  void _toggleWishlist() {
    toggleWishlistProduct(ref: ref, context: context, product: _product);
  }

  @override
  Widget build(BuildContext context) {
    final Product product = _product;
    final bool saved = ref
        .watch(wishlistControllerProvider)
        .contains(product.id);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final IconData icon = iconForCategory(product.categoryId);

    return MouseRegion(
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : AppDurations.fast,
        curve: AppCurves.standard,
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: _hovered ? const Color(0xFFB8C0C0) : AppColors.border,
          ),
          boxShadow: _hovered ? AppShadows.raised : AppShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openDetails,
            mouseCursor: SystemMouseCursors.click,
            splashColor: const Color(0x0F0F1111),
            highlightColor: const Color(0x080F1111),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(
                        url: product.imageUrl,
                        seed: product.id,
                        icon: icon,
                        semanticLabel: product.title,
                      ),
                      if (product.isOnSale)
                        Positioned(
                          top: AppSpacing.sm,
                          left: AppSpacing.sm,
                          child: DiscountBadge(
                            label: '-${product.discountPercent}%',
                          ),
                        ),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: _WishlistButton(
                          saved: saved,
                          productTitle: product.title,
                          onPressed: _toggleWishlist,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    10,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 16,
                        child: Text(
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
                        ),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        height: 38,
                        child: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.38,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 20,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: RatingStars(
                              rating: product.rating,
                              size: 15,
                              reviewCount: product.reviewCount,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 24,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: PriceTag(
                              price: product.price,
                              originalPrice: product.listPrice,
                              size: PriceTagSize.small,
                              showDiscountBadge: false,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 18,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            product.inStock
                                ? (product.isLowStock
                                      ? 'Only ${product.stock} left in stock'
                                      : 'In stock')
                                : 'Currently unavailable',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.inter(
                              fontSize: 12,
                              fontWeight: product.inStock
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              height: 1.3,
                              color: !product.inStock
                                  ? AppColors.textSecondary
                                  : (product.isLowStock
                                        ? AppColors.error
                                        : AppColors.success),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ShopZoneButton(
                        label: product.inStock ? 'Add to cart' : 'Out of stock',
                        dense: true,
                        fullWidth: true,
                        onPressed: product.inStock ? _addToCart : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WishlistButton extends StatelessWidget {
  const _WishlistButton({
    required this.saved,
    required this.productTitle,
    required this.onPressed,
  });

  final bool saved;
  final String productTitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String label = saved
        ? 'Remove $productTitle from wishlist'
        : 'Save $productTitle to wishlist';
    return Tooltip(
      message: saved ? 'Remove from wishlist' : 'Save to wishlist',
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Colors.white.withValues(alpha: 0.94),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            mouseCursor: SystemMouseCursors.click,
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 19,
                color: saved ? AppColors.error : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Responsive grid that lays product cards out in equal-width rows.
///
/// Rows are built explicitly (instead of a fixed-aspect grid) so cards keep
/// their natural height at every width without ever overflowing.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    this.spacing = AppSpacing.lg,
    this.columns,
  });

  /// Products to render, in display order.
  final List<Product> products;

  /// Gap between cards horizontally and vertically.
  final double spacing;

  /// Optional explicit column count. When omitted the count is chosen from the
  /// available width.
  final int? columns;

  static int columnsForWidth(double width) {
    if (width < 420) return 2;
    if (width < 760) return 3;
    if (width < 1100) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = (columns ?? columnsForWidth(constraints.maxWidth))
            .clamp(1, 6);
        final List<Widget> rows = <Widget>[];
        for (int start = 0; start < products.length; start += count) {
          final List<Product> rowProducts = products.sublist(
            start,
            (start + count).clamp(0, products.length),
          );
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < count; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  Expanded(
                    child: i < rowProducts.length
                        ? ProductCard(
                            key: ValueKey<String>(rowProducts[i].id),
                            product: rowProducts[i],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
          if (start + count < products.length) {
            rows.add(SizedBox(height: spacing));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Placeholder card matching the footprint of a [ProductCard].
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ShimmerBox(borderRadius: BorderRadius.zero),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              12,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerBox(width: 64, height: 10),
                SizedBox(height: 10),
                ShimmerBox(height: 13),
                SizedBox(height: 6),
                ShimmerBox(width: 120, height: 13),
                SizedBox(height: 12),
                ShimmerBox(width: 88, height: 14),
                SizedBox(height: 10),
                ShimmerBox(width: 72, height: 18),
                SizedBox(height: 12),
                ShimmerBox(height: 38),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid of shimmering [ProductCardSkeleton]s shown while product data loads.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, this.itemCount = 5, this.columns});

  /// Number of placeholder cards to render.
  final int itemCount;

  /// Optional explicit column count.
  final int? columns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count =
            (columns ?? ProductGrid.columnsForWidth(constraints.maxWidth))
                .clamp(1, 6);
        const double spacing = AppSpacing.lg;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int start = 0; start < itemCount; start += count) ...[
              if (start > 0) const SizedBox(height: spacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: spacing),
                    Expanded(
                      child: start + i < itemCount
                          ? const ProductCardSkeleton()
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
