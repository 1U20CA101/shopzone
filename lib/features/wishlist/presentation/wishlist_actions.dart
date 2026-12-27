import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../cart/presentation/cart_actions.dart';
import '../../cart/presentation/providers/cart_providers.dart';
import '../../catalog/domain/models/product.dart';
import 'providers/wishlist_providers.dart';

/// Adds or removes [product] from the wishlist and confirms the change with a
/// short SnackBar. Returns `true` when the product is saved afterwards.
bool toggleWishlistProduct({
  required WidgetRef ref,
  required BuildContext context,
  required Product product,
}) {
  final GoRouter router = GoRouter.of(context);
  final bool saved = ref
      .read(wishlistControllerProvider.notifier)
      .toggle(product.id);
  if (saved) {
    showAppSnackBar(
      context,
      'Saved to wishlist',
      actionLabel: 'View wishlist',
      onAction: () => router.push(AppRoutes.wishlist),
    );
  } else {
    showAppSnackBar(context, 'Removed from wishlist');
  }
  return saved;
}

/// Removes [productId] from the wishlist with confirmation feedback.
void removeFromWishlist({
  required WidgetRef ref,
  required BuildContext context,
  required String productId,
}) {
  ref.read(wishlistControllerProvider.notifier).remove(productId);
}

/// Saves [product] on the wishlist (if it is not already there) and removes it
/// from the cart, confirming the move with a SnackBar link to the wishlist.
void moveCartItemToWishlist({
  required WidgetRef ref,
  required BuildContext context,
  required Product product,
}) {
  final WishlistController wishlist = ref.read(
    wishlistControllerProvider.notifier,
  );
  if (!wishlist.isSaved(product.id)) wishlist.toggle(product.id);
  ref.read(cartControllerProvider.notifier).remove(product.id);
  final GoRouter router = GoRouter.of(context);
  showAppSnackBar(
    context,
    'Saved for later',
    actionLabel: 'View wishlist',
    onAction: () => router.push(AppRoutes.wishlist),
  );
}

/// Adds one unit of every available product on the wishlist to the cart.
///
/// Out-of-stock products and lines already at their maximum quantity are
/// skipped. A single SnackBar summarises the result. Returns the number of
/// products that were added.
int addWishlistProductsToCart({
  required WidgetRef ref,
  required BuildContext context,
  required List<Product> products,
}) {
  int added = 0;
  for (final Product product in products) {
    final bool addedProduct = addProductToCart(
      ref: ref,
      context: context,
      product: product,
      announce: false,
    );
    if (addedProduct) added++;
  }
  final GoRouter router = GoRouter.of(context);
  if (added > 0) {
    showAppSnackBar(
      context,
      'Added $added ${added == 1 ? 'item' : 'items'} to cart',
      actionLabel: 'View cart',
      onAction: () => router.push(AppRoutes.cart),
    );
  } else {
    showAppSnackBar(
      context,
      'No items were added. Check stock or the quantities already in your '
      'cart.',
    );
  }
  return added;
}
