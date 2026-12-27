import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/app_snackbar.dart';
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
