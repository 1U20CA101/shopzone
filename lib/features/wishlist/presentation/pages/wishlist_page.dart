import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/presentation/widgets/catalog_header.dart';
import '../../../catalog/presentation/widgets/product_card.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../providers/wishlist_providers.dart';
import '../wishlist_actions.dart';

/// Saved products page at `/wishlist`.
///
/// Lists every product the shopper has hearted, newest first, in the same
/// responsive product grid used across the storefront. Shoppers can add items
/// straight to the cart, move the whole list to the cart or clear it. The
/// wishlist is stored on the device by [WishlistController].
class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clear your wishlist?'),
          content: const Text(
            'This removes every saved product from your wishlist. Items in '
            'your cart are not affected.',
          ),
          actions: <Widget>[
            TextButton(
              key: const ValueKey<String>('wishlist-clear-cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: const ValueKey<String>('wishlist-clear-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear wishlist'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    ref.read(wishlistControllerProvider.notifier).clear();
    if (!context.mounted) return;
    showAppSnackBar(context, 'Wishlist cleared');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Product>> productsAsync = ref.watch(
      wishlistProductsProvider,
    );
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final bool hasData = productsAsync.hasValue;
    final List<Product> products = productsAsync.value ?? const <Product>[];
    final bool showError = productsAsync.hasError && !hasData;

    final Widget body;
    String stateKey;
    if (showError) {
      stateKey = 'wishlist-error';
      final Object? error = productsAsync.error;
      body = ErrorStateView(
        title: 'We could not load your wishlist',
        message: error is Failure ? error.message : null,
        onRetry: () => ref.invalidate(wishlistProductsProvider),
      );
    } else if (!hasData) {
      stateKey = 'wishlist-loading';
      body = const ProductGridSkeleton(
        key: ValueKey<String>('wishlist-loading-skeleton'),
        itemCount: 4,
      );
    } else if (products.isEmpty) {
      stateKey = 'wishlist-empty';
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: EmptyStateView(
            icon: Icons.favorite_border_rounded,
            title: 'Your wishlist is empty',
            message:
                'Tap the heart on any product to save it here for later. '
                'Your wishlist stays saved on this device between visits.',
            actionLabel: 'Browse products',
            onAction: () => context.go(AppRoutes.products),
          ),
        ),
      );
    } else {
      stateKey = 'wishlist-${products.map((Product p) => p.id).join('|')}';
      body = _WishlistContent(
        products: products,
        reduceMotion: reduceMotion,
        onAddAll: () => addWishlistProductsToCart(
          ref: ref,
          context: context,
          products: products,
        ),
        onClear: () => _confirmClear(context, ref),
      );
    }

    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CatalogHeader(
            title: 'Your Wishlist',
            eyebrow: 'Saved for later',
            description:
                'Keep track of products you love. Add them to your cart when '
                'the time is right, or clear the list whenever you like.',
            icon: Icons.favorite_border_rounded,
            breadcrumbLabel: 'Wishlist',
            total: products.isNotEmpty ? products.length : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          ContentContainer(
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : AppDurations.medium,
              switchInCurve: AppCurves.standard,
              switchOutCurve: AppCurves.standard,
              child: KeyedSubtree(key: ValueKey<String>(stateKey), child: body),
            ),
          ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }
}

class _WishlistContent extends StatelessWidget {
  const _WishlistContent({
    required this.products,
    required this.reduceMotion,
    required this.onAddAll,
    required this.onClear,
  });

  final List<Product> products;
  final bool reduceMotion;
  final VoidCallback onAddAll;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final Widget heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '${products.length} saved ${products.length == 1 ? 'product' : 'products'}',
          style: AppTypography.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Hearted items appear here first.',
          style: AppTypography.caption.copyWith(fontSize: 13),
        ),
      ],
    );

    final Widget actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        ShopZoneButton(
          key: const ValueKey<String>('wishlist-add-all'),
          label: 'Add all to cart',
          leadingIcon: Icons.add_shopping_cart_rounded,
          variant: ShopZoneButtonVariant.primary,
          dense: true,
          onPressed: onAddAll,
        ),
        ShopZoneButton(
          key: const ValueKey<String>('wishlist-clear'),
          label: 'Clear wishlist',
          leadingIcon: Icons.delete_outline_rounded,
          variant: ShopZoneButtonVariant.outline,
          dense: true,
          onPressed: onClear,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              if (constraints.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    heading,
                    const SizedBox(height: AppSpacing.md),
                    actions,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: heading),
                  const SizedBox(width: AppSpacing.lg),
                  actions,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _WishlistReveal(
          reduceMotion: reduceMotion,
          child: ProductGrid(products: products),
        ),
      ],
    );
  }
}

/// Subtle fade-and-rise entrance for the wishlist grid that respects the
/// platform's reduced-motion setting.
class _WishlistReveal extends StatelessWidget {
  const _WishlistReveal({required this.reduceMotion, required this.child});

  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppDurations.medium,
      curve: AppCurves.emphasized,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
