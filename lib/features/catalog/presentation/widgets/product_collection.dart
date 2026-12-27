import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../domain/models/product.dart';
import 'product_card.dart';

/// Responsive presentation of a set of products.
///
/// Phones and tablets get a swipeable horizontal rail of fixed-width cards;
/// laptops and desktops get the full responsive [ProductGrid].
class ProductCollection extends StatelessWidget {
  const ProductCollection({
    super.key,
    required this.products,
    this.rail = true,
  });

  /// Products to show, in display order.
  final List<Product> products;

  /// Whether compact screens may use a horizontal rail.
  final bool rail;

  /// Card width used by the horizontal rail on compact screens.
  static double railItemWidth(BuildContext context) {
    return Responsive.value<double>(
      context,
      mobile: 176,
      tablet: 204,
      laptop: 216,
      desktop: 232,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final ScreenSize size = Responsive.sizeOf(context);
    final bool horizontal =
        rail && (size == ScreenSize.mobile || size == ScreenSize.tablet);
    if (horizontal) {
      final double width = railItemWidth(context);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < products.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  right: i == products.length - 1 ? 0 : AppSpacing.md,
                ),
                child: SizedBox(
                  width: width,
                  child: ProductCard(
                    key: ValueKey<String>('rail-${products[i].id}'),
                    product: products[i],
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return ProductGrid(products: products);
  }
}

/// Shimmering placeholder matching the [ProductCollection] layout.
class ProductCollectionSkeleton extends StatelessWidget {
  const ProductCollectionSkeleton({super.key, this.itemCount = 5});

  /// Number of placeholder cards to render.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final ScreenSize size = Responsive.sizeOf(context);
    final bool horizontal =
        size == ScreenSize.mobile || size == ScreenSize.tablet;
    if (horizontal) {
      final double width = ProductCollection.railItemWidth(context);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < itemCount; i++)
              Padding(
                padding: EdgeInsets.only(
                  right: i == itemCount - 1 ? 0 : AppSpacing.md,
                ),
                child: SizedBox(
                  width: width,
                  child: const ProductCardSkeleton(),
                ),
              ),
          ],
        ),
      );
    }
    return ProductGridSkeleton(itemCount: itemCount);
  }
}
