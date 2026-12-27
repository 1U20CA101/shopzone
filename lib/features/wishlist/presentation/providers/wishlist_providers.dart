import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/storage/storage_service.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Saved-for-later product ids, persisted on the device.
///
/// Newest saves appear first. Saving the same product twice is a no-op and
/// [toggle] returns whether the product is saved afterwards.
class WishlistController extends Notifier<List<String>> {
  /// Upper bound on saved products to keep local storage compact.
  static const int maxItems = 60;

  @override
  List<String> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    final List<Object?>? stored = storage.getJsonList(
      StorageKeys.wishlistItems,
    );
    if (stored == null) return const <String>[];
    final List<String> ids = <String>[];
    for (final Object? raw in stored) {
      if (raw is! String || raw.trim().isEmpty) continue;
      if (!ids.contains(raw)) ids.add(raw);
      if (ids.length >= maxItems) break;
    }
    return List<String>.unmodifiable(ids);
  }

  /// Whether [productId] is currently saved.
  bool isSaved(String productId) => state.contains(productId);

  /// Adds [productId] if missing, removes it otherwise. Returns the new state.
  bool toggle(String productId) {
    if (state.contains(productId)) {
      remove(productId);
      return false;
    }
    _commit(<String>[productId, ...state].take(maxItems).toList());
    return true;
  }

  /// Removes [productId] from the wishlist.
  void remove(String productId) {
    if (!state.contains(productId)) return;
    _commit(
      state.where((String id) => id != productId).toList(growable: false),
    );
  }

  /// Removes every saved product.
  void clear() {
    if (state.isEmpty) return;
    _commit(const <String>[]);
  }

  void _commit(List<String> ids) {
    state = List<String>.unmodifiable(ids);
    unawaited(
      ref.read(storageServiceProvider).setJson(StorageKeys.wishlistItems, ids),
    );
  }
}

/// Product ids saved to the wishlist, newest first.
final wishlistControllerProvider =
    NotifierProvider<WishlistController, List<String>>(WishlistController.new);

/// Number of products on the wishlist.
final wishlistCountProvider = Provider<int>(
  (Ref ref) => ref.watch(wishlistControllerProvider).length,
);

/// Wishlist ids resolved against the live catalog in saved order.
final wishlistProductsProvider = FutureProvider<List<Product>>((Ref ref) async {
  final List<String> ids = ref.watch(wishlistControllerProvider);
  if (ids.isEmpty) return const <Product>[];
  final Result<List<Product>> result = await ref
      .watch(catalogRepositoryProvider)
      .getProductsByIds(ids);
  final List<Product> products = result.dataOrNull ?? const <Product>[];
  if (result.isSuccess) {
    // Forget saved ids that no longer exist in the catalog so the wishlist
    // count always matches the products shown on the page.
    final Set<String> known = <String>{
      for (final Product product in products) product.id,
    };
    final List<String> missingIds = ids
        .where((String id) => !known.contains(id))
        .toList(growable: false);
    if (missingIds.isNotEmpty) {
      final WishlistController controller = ref.read(
        wishlistControllerProvider.notifier,
      );
      scheduleMicrotask(() {
        for (final String id in missingIds) {
          controller.remove(id);
        }
      });
    }
  }
  return products;
});
