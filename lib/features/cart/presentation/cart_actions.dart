import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../catalog/domain/models/product.dart';
import '../domain/models/cart_line.dart';
import 'providers/cart_providers.dart';

/// Returns how many units of [productId] are currently in the cart.
int cartQuantityFor(WidgetRef ref, String productId) {
  return ref
      .read(cartControllerProvider)
      .where((CartLine line) => line.productId == productId)
      .fold<int>(0, (int total, CartLine line) => total + line.quantity);
}

/// Adds [product] to the cart, respecting stock limits and giving consistent
/// SnackBar feedback.
///
/// Returns `true` when the cart was updated. When [announce] is false no
/// SnackBar is shown, which is useful for flows that navigate immediately
/// (for example "Buy now").
bool addProductToCart({
  required WidgetRef ref,
  required BuildContext context,
  required Product product,
  int quantity = 1,
  bool announce = true,
}) {
  final GoRouter router = GoRouter.of(context);
  if (!product.inStock) {
    if (announce) {
      showAppSnackBar(context, 'This item is currently unavailable.');
    }
    return false;
  }

  final int cap = product.maxOrderQuantity;
  final int inCart = cartQuantityFor(ref, product.id);
  if (inCart >= cap) {
    if (announce) {
      showAppSnackBar(
        context,
        'You already have the maximum available quantity in your cart.',
        actionLabel: 'View cart',
        onAction: () => router.push(AppRoutes.cart),
      );
    }
    return false;
  }

  ref
      .read(cartControllerProvider.notifier)
      .add(product.id, quantity: quantity, maxQuantity: cap);

  if (announce) {
    showAppSnackBar(
      context,
      'Added to cart',
      actionLabel: 'View cart',
      onAction: () => router.push(AppRoutes.cart),
    );
  }
  return true;
}

/// Removes [entry] from the cart with a SnackBar that can restore it.
///
/// The undo action re-adds the same quantity, respecting the product's order
/// limit, so accidental deletions are always recoverable.
void removeCartItem({
  required WidgetRef ref,
  required BuildContext context,
  required CartEntry entry,
  bool announce = true,
}) {
  final Product product = entry.product;
  final int quantity = entry.quantity;
  final CartController controller = ref.read(cartControllerProvider.notifier);
  controller.remove(product.id);
  if (!announce) return;

  showAppSnackBar(
    context,
    'Removed from cart',
    actionLabel: 'Undo',
    onAction: () => controller.add(
      product.id,
      quantity: quantity,
      maxQuantity: product.maxOrderQuantity,
    ),
  );
}
