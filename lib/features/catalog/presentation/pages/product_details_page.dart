import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/price_tag.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../navigation/domain/models/delivery_location.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../navigation/presentation/providers/navigation_providers.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../../../wishlist/presentation/providers/wishlist_providers.dart';
import '../../../wishlist/presentation/wishlist_actions.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_review.dart';
import '../providers/catalog_providers.dart';
import '../widgets/product_card.dart';
import '../widgets/product_collection.dart';
import '../widgets/product_image.dart';

/// Full product details page with gallery, buying controls, specifications,
/// customer reviews and related products.
class ProductDetailsPage extends ConsumerStatefulWidget {
  const ProductDetailsPage({super.key, required this.productId});

  /// Identifier of the product to display.
  final String productId;

  @override
  ConsumerState<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends ConsumerState<ProductDetailsPage> {
  int _selectedImage = 0;
  int _quantity = 1;
  String? _recordedProductId;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Product> productAsync = ref.watch(
      productDetailsProvider(widget.productId),
    );
    final Product? loaded = productAsync.value;
    if (loaded != null && _recordedProductId != loaded.id) {
      _recordedProductId = loaded.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(recentlyViewedControllerProvider.notifier).record(loaded.id);
      });
    }

    return StorefrontLayout(
      child: productAsync.when(
        loading: () => const _ProductDetailsLoading(),
        error: (Object error, StackTrace _) =>
            _ProductDetailsError(productId: widget.productId, error: error),
        data: (Product product) {
          final int imageCount = product.imageUrls.length;
          final int selected = imageCount == 0
              ? 0
              : _selectedImage.clamp(0, imageCount - 1);
          final int maxQuantity = product.maxOrderQuantity;
          final int quantity = maxQuantity <= 0
              ? 1
              : _quantity.clamp(1, maxQuantity);
          return _ProductDetailsContent(
            product: product,
            selectedImage: selected,
            quantity: quantity,
            onSelectImage: (int index) {
              if (index == _selectedImage) return;
              setState(() => _selectedImage = index);
            },
            onQuantityChanged: (int value) {
              setState(() => _quantity = value);
            },
          );
        },
      ),
    );
  }
}

class _ProductDetailsContent extends ConsumerWidget {
  const _ProductDetailsContent({
    required this.product,
    required this.selectedImage,
    required this.quantity,
    required this.onSelectImage,
    required this.onQuantityChanged,
  });

  final Product product;
  final int selectedImage;
  final int quantity;
  final ValueChanged<int> onSelectImage;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScreenSize size = Responsive.sizeOf(context);
    final bool wide = size == ScreenSize.laptop || size == ScreenSize.desktop;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        ContentContainer(child: _Breadcrumbs(product: product)),
        const SizedBox(height: AppSpacing.md),
        ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MainCard(
                product: product,
                wide: wide,
                selectedImage: selectedImage,
                onSelectImage: onSelectImage,
                quantity: quantity,
                onQuantityChanged: onQuantityChanged,
              ),
              const SizedBox(height: AppSpacing.xl),
              _ProductInfoSections(product: product),
              const SizedBox(height: AppSpacing.section),
              _RelatedProducts(productId: product.id),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ],
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final String department =
        navDepartmentById(product.categoryId)?.label ?? 'Departments';
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      runSpacing: 2,
      children: [
        _CrumbLink(label: 'Home', onTap: () => context.go(AppRoutes.home)),
        const _CrumbChevron(),
        _CrumbLink(
          label: department,
          onTap: () => context.go(AppRoutes.category(product.categoryId)),
        ),
        const _CrumbChevron(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Text(
            product.subcategory.isEmpty ? 'Product' : product.subcategory,
            style: AppTypography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CrumbLink extends StatelessWidget {
  const _CrumbLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverTappable(
      onTap: onTap,
      hoverColor: const Color(0x0A007185),
      borderRadius: AppRadius.xsAll,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      semanticLabel: label,
      child: Text(
        label,
        style: AppTypography.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.3,
          color: AppColors.link,
        ),
      ),
    );
  }
}

class _CrumbChevron extends StatelessWidget {
  const _CrumbChevron();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.chevron_right_rounded,
      size: 16,
      color: Color(0xFF8A9196),
    );
  }
}

class _MainCard extends StatelessWidget {
  const _MainCard({
    required this.product,
    required this.wide,
    required this.selectedImage,
    required this.onSelectImage,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final Product product;
  final bool wide;
  final int selectedImage;
  final ValueChanged<int> onSelectImage;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final Widget gallery = _ProductGallery(
      product: product,
      selectedIndex: selectedImage,
      onSelect: onSelectImage,
    );
    final Widget info = _ProductInfo(
      product: product,
      quantity: quantity,
      onQuantityChanged: onQuantityChanged,
    );

    return Container(
      padding: EdgeInsets.all(wide ? AppSpacing.xxl : AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: gallery),
                const SizedBox(width: AppSpacing.xxxl),
                Expanded(flex: 10, child: info),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                gallery,
                const SizedBox(height: AppSpacing.xl),
                info,
              ],
            ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({
    required this.product,
    required this.selectedIndex,
    required this.onSelect,
  });

  final Product product;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final List<String> images = product.imageUrls;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final String url = images.isEmpty
        ? ''
        : images[selectedIndex.clamp(0, images.length - 1)];
    final IconData icon = iconForCategory(product.categoryId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.mdAll,
            child: AspectRatio(
              aspectRatio: 1,
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AppDurations.medium,
                switchInCurve: AppCurves.standard,
                switchOutCurve: AppCurves.standard,
                child: ProductImage(
                  key: ValueKey<String>('gallery-${product.id}-$selectedIndex'),
                  url: url,
                  seed: product.id,
                  icon: icon,
                  semanticLabel:
                      '${product.title}, image ${selectedIndex + 1} of '
                      '${images.isEmpty ? 1 : images.length}',
                ),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < images.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      right: i == images.length - 1 ? 0 : 10,
                    ),
                    child: _GalleryThumbnail(
                      url: images[i],
                      seed: '${product.id}-$i',
                      icon: icon,
                      index: i,
                      total: images.length,
                      selected: i == selectedIndex,
                      onTap: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _GalleryThumbnail extends StatelessWidget {
  const _GalleryThumbnail({
    required this.url,
    required this.seed,
    required this.icon,
    required this.index,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final String seed;
  final IconData icon;
  final int index;
  final int total;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'View image ${index + 1} of $total',
      child: Semantics(
        button: true,
        selected: selected,
        label: 'View image ${index + 1} of $total',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.smAll,
          mouseCursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppDurations.fast,
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: AppRadius.smAll,
              border: Border.all(
                color: selected ? AppColors.accentOrange : AppColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ProductImage(
              url: url,
              seed: seed,
              icon: icon,
              semanticLabel: 'Product thumbnail ${index + 1}',
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductInfo extends ConsumerWidget {
  const _ProductInfo({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool saved = ref
        .watch(wishlistControllerProvider)
        .contains(product.id);
    final DeliveryLocation location = ref.watch(deliveryLocationProvider);
    final bool inStock = product.inStock;
    final int maxQuantity = product.maxOrderQuantity;
    final String warranty =
        product.specs['Warranty'] ?? '2-year limited warranty';

    final Widget addToCart = ShopZoneButton(
      label: inStock ? 'Add to cart' : 'Currently unavailable',
      leadingIcon: Icons.add_shopping_cart_rounded,
      onPressed: inStock
          ? () => addProductToCart(
              ref: ref,
              context: context,
              product: product,
              quantity: quantity,
            )
          : null,
    );
    final Widget buyNow = ShopZoneButton(
      label: 'Buy now',
      variant: ShopZoneButtonVariant.accent,
      leadingIcon: Icons.flash_on_rounded,
      onPressed: inStock
          ? () {
              final bool added = addProductToCart(
                ref: ref,
                context: context,
                product: product,
                quantity: quantity,
              );
              if (added) context.go(AppRoutes.cart);
            }
          : null,
    );
    final Widget wishlist = ShopZoneButton(
      label: saved ? 'Saved to wishlist' : 'Add to list',
      variant: ShopZoneButtonVariant.outline,
      leadingIcon: saved
          ? Icons.favorite_rounded
          : Icons.favorite_border_rounded,
      onPressed: () =>
          toggleWishlistProduct(ref: ref, context: context, product: product),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HoverTappable(
          onTap: () =>
              context.go(AppRoutes.searchResults(query: product.brand)),
          hoverColor: const Color(0x0A007185),
          borderRadius: AppRadius.xsAll,
          semanticLabel: 'Shop more from ${product.brand}',
          child: Text(
            product.brand,
            style: AppTypography.link.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(product.title, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            RatingStars(rating: product.rating, size: 18, showValue: true),
            Text(
              '${AppFormatters.compactCount(product.reviewCount)} ratings',
              style: AppTypography.caption.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Divider(height: 1),
        ),
        PriceTag(
          price: product.price,
          originalPrice: product.listPrice,
          size: PriceTagSize.large,
          showSavings: true,
        ),
        const SizedBox(height: AppSpacing.md),
        _InlineNote(
          icon: Icons.local_shipping_outlined,
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: 'FREE delivery ',
                  style: AppTypography.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: AppColors.success,
                  ),
                ),
                TextSpan(
                  text:
                      'to ${location.shortLabel} on orders over \$35. '
                      'Ships from and sold by ShopZone.',
                  style: AppTypography.inter(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _StockStatus(product: product),
        if (inStock) ...[
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(
                'Quantity:',
                style: AppTypography.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _QuantityStepper(
                value: quantity,
                min: 1,
                max: maxQuantity,
                onChanged: onQuantityChanged,
              ),
              if (product.isLowStock) ...[
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    'Max $maxQuantity per order',
                    style: AppTypography.caption,
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool stack = constraints.maxWidth < 380;
            if (stack) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  addToCart,
                  const SizedBox(height: 10),
                  buyNow,
                  const SizedBox(height: 10),
                  wishlist,
                ],
              );
            }
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: 10,
              children: [addToCart, buyNow, wishlist],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: [
            const _TrustPoint(
              icon: Icons.lock_outline_rounded,
              label: 'Secure transaction',
            ),
            const _TrustPoint(
              icon: Icons.assignment_return_outlined,
              label: '30-day returns',
            ),
            _TrustPoint(icon: Icons.verified_user_outlined, label: warranty),
          ],
        ),
      ],
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 19, color: AppColors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: child),
      ],
    );
  }
}

class _StockStatus extends StatelessWidget {
  const _StockStatus({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (!product.inStock) {
      return Row(
        children: [
          const Icon(Icons.cancel_outlined, size: 19, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Currently unavailable. We do not know when or if this item '
              'will be back in stock.',
              style: AppTypography.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      );
    }
    if (product.isLowStock) {
      return Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 19,
            color: AppColors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Only ${product.stock} left in stock - order soon.',
              style: AppTypography.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.4,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 19,
          color: AppColors.success,
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'In stock',
          style: AppTypography.inter(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Ships within 24 hours',
            style: AppTypography.caption.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Decrease quantity',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            alignment: Alignment.center,
            child: Text(
              '$value',
              style: AppTypography.inter(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Increase quantity',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _TrustPoint extends StatelessWidget {
  const _TrustPoint({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProductInfoSections extends StatelessWidget {
  const _ProductInfoSections({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final Widget about = _InfoCard(
      title: 'About this item',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final String feature in product.features)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTypography.inter(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (product.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(product.description, style: AppTypography.bodySecondary),
          ],
        ],
      ),
    );

    final Widget specs = _InfoCard(
      title: 'Product specifications',
      child: Column(
        children: [
          for (int i = 0; i < product.specs.entries.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: i == product.specs.entries.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color(0xFFE7E9E9)),
                      ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      product.specs.keys.elementAt(i),
                      style: AppTypography.caption.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      product.specs.values.elementAt(i),
                      style: AppTypography.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final Widget reviews = _ReviewsCard(product: product);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 960;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    about,
                    const SizedBox(height: AppSpacing.lg),
                    reviews,
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [specs],
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            about,
            const SizedBox(height: AppSpacing.lg),
            specs,
            const SizedBox(height: AppSpacing.lg),
            reviews,
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _ReviewsCard extends StatelessWidget {
  const _ReviewsCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<({int stars, int percent})> distribution = _distributionFor(
      product.rating,
    );
    return _InfoCard(
      title: 'Customer reviews',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: textTheme.displaySmall,
                      ),
                      const SizedBox(width: 6),
                      Text('out of 5', style: AppTypography.caption),
                    ],
                  ),
                  const SizedBox(height: 2),
                  RatingStars(rating: product.rating, size: 18),
                  const SizedBox(height: 4),
                  Text(
                    '${AppFormatters.compactCount(product.reviewCount)} global ratings',
                    style: AppTypography.caption,
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Column(
                  children: [
                    for (final ({int stars, int percent}) row in distribution)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${row.stars} star',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.link,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: AppRadius.pillAll,
                                child: LinearProgressIndicator(
                                  value: row.percent / 100,
                                  minHeight: 8,
                                  backgroundColor: AppColors.disabled,
                                  color: row.stars >= 4
                                      ? AppColors.star
                                      : AppColors.accentOrange,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 34,
                              child: Text(
                                '${row.percent}%',
                                textAlign: TextAlign.right,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1),
          ),
          Text(
            'Top reviews from the United States',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (product.reviews.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'No written reviews yet. Be the first to share your thoughts.',
                style: AppTypography.bodySecondary,
              ),
            )
          else
            for (int i = 0; i < product.reviews.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _ReviewTile(review: product.reviews[i]),
            ],
        ],
      ),
    );
  }

  static List<({int stars, int percent})> _distributionFor(double rating) {
    final double clamped = rating.clamp(0.0, 5.0);
    final double five = (clamped - 3.0).clamp(0.4, 5.0) * 0.6;
    final double four = 0.25 + (4.5 - clamped).clamp(0.0, 1.0) * 0.05;
    const double three = 0.12;
    const double two = 0.07;
    const double one = 0.05;
    final double total = five + four + three + two + one;
    final int p5 = (five / total * 100).round();
    final int p4 = (four / total * 100).round();
    final int p3 = (three / total * 100).round();
    final int p2 = (two / total * 100).round();
    final int p1 = (100 - p5 - p4 - p3 - p2).clamp(1, 100);
    return <({int stars, int percent})>[
      (stars: 5, percent: p5),
      (stars: 4, percent: p4),
      (stars: 3, percent: p3),
      (stars: 2, percent: p2),
      (stars: 1, percent: p1),
    ];
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ProductReview review;

  String get _initials {
    final List<String> parts = review.author
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initials,
                  style: AppTypography.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentText,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: AppTypography.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        RatingStars(rating: review.rating.toDouble(), size: 14),
                        Text(
                          AppFormatters.date(review.date),
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(review.title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            review.body,
            style: AppTypography.inter(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
          if (review.verifiedPurchase)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 15,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Verified Purchase',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RelatedProducts extends ConsumerWidget {
  const _RelatedProducts({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Product>> related = ref.watch(
      relatedProductsProvider(productId),
    );
    return related.when(
      data: (List<Product> items) {
        final List<Product> shown = items.take(5).toList(growable: false);
        if (shown.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(
              title: 'Products related to this item',
              subtitle: 'Shoppers who viewed this item also considered these.',
            ),
            const SizedBox(height: AppSpacing.lg),
            ProductCollection(products: shown),
          ],
        );
      },
      loading: () => const ProductCollectionSkeleton(itemCount: 5),
      error: (Object error, StackTrace _) => const SizedBox.shrink(),
    );
  }
}

class _ProductDetailsLoading extends StatelessWidget {
  const _ProductDetailsLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ShimmerBox(width: 220, height: 14),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool wide = constraints.maxWidth >= 860;
                    const Widget gallery = AspectRatio(
                      aspectRatio: 1,
                      child: ShimmerBox(borderRadius: AppRadius.mdAll),
                    );
                    const Widget info = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ShimmerBox(width: 90, height: 14),
                        SizedBox(height: 12),
                        ShimmerBox(height: 24),
                        SizedBox(height: 8),
                        ShimmerBox(width: 260, height: 24),
                        SizedBox(height: 18),
                        ShimmerBox(width: 150, height: 16),
                        SizedBox(height: 22),
                        ShimmerBox(width: 140, height: 30),
                        SizedBox(height: 18),
                        ShimmerBox(width: 280, height: 14),
                        SizedBox(height: 10),
                        ShimmerBox(width: 180, height: 14),
                        SizedBox(height: 24),
                        ShimmerBox(width: 120, height: 40),
                        SizedBox(height: 20),
                        ShimmerBox(width: 320, height: 44),
                      ],
                    );
                    if (wide) {
                      return const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 11, child: gallery),
                          SizedBox(width: AppSpacing.xxxl),
                          Expanded(flex: 10, child: info),
                        ],
                      );
                    }
                    return const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        gallery,
                        SizedBox(height: AppSpacing.xl),
                        info,
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const ShimmerBox(height: 140, borderRadius: AppRadius.mdAll),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductDetailsError extends ConsumerWidget {
  const _ProductDetailsError({required this.productId, required this.error});

  final String productId;
  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? message = error is Failure
        ? (error as Failure).message
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
      child: ContentContainer(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorStateView(
                  title: 'Product not available',
                  message:
                      message ??
                      'We could not load this product right now. Please try '
                          'again.',
                  onRetry: () =>
                      ref.invalidate(productDetailsProvider(productId)),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: ShopZoneButton(
                    label: 'Continue shopping',
                    variant: ShopZoneButtonVariant.outline,
                    leadingIcon: Icons.storefront_outlined,
                    onPressed: () => context.go(AppRoutes.home),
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
