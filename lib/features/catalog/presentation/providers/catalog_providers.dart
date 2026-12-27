import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/storage/storage_service.dart';
import '../../data/repositories/mock_catalog_repository.dart';
import '../../data/repositories/remote_catalog_repository.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../../domain/repositories/catalog_repository.dart';

/// The active catalog repository, chosen by `USE_MOCK_DATA`.
final catalogRepositoryProvider = Provider<CatalogRepository>((Ref ref) {
  if (AppConfig.useMockData) return const MockCatalogRepository();
  return RemoteCatalogRepository(ref.watch(apiClientProvider));
});

/// All departments, used by the home grid, category directory and filters.
final categoriesProvider = FutureProvider<List<ProductCategory>>((
  Ref ref,
) async {
  final Result<List<ProductCategory>> result = await ref
      .watch(catalogRepositoryProvider)
      .getCategories();
  return result.fold(
    onSuccess: (List<ProductCategory> data) => data,
    onFailure: (Failure failure) => throw failure,
  );
});

/// Runs a catalog query (search, filters, sort, paging) against the active
/// repository. Results are cached per [ProductQuery] value.
final productQueryProvider = FutureProvider.family<ProductPage, ProductQuery>((
  Ref ref,
  ProductQuery query,
) async {
  final Result<ProductPage> result = await ref
      .watch(catalogRepositoryProvider)
      .queryProducts(query);
  return result.fold(
    onSuccess: (ProductPage data) => data,
    onFailure: (Failure failure) => throw failure,
  );
});

/// A single product looked up by id.
final productDetailsProvider = FutureProvider.family<Product, String>((
  Ref ref,
  String productId,
) async {
  final Result<Product> result = await ref
      .watch(catalogRepositoryProvider)
      .getProductById(productId);
  return result.fold(
    onSuccess: (Product data) => data,
    onFailure: (Failure failure) => throw failure,
  );
});

/// Products related to [productId], used on the details page.
final relatedProductsProvider = FutureProvider.family<List<Product>, String>((
  Ref ref,
  String productId,
) async {
  final Result<List<Product>> result = await ref
      .watch(catalogRepositoryProvider)
      .getRelatedProducts(productId);
  return result.dataOrNull ?? const <Product>[];
});

/// Recently viewed product ids (most recent first), persisted on device.
class RecentlyViewedController extends Notifier<List<String>> {
  /// Maximum number of products kept in history.
  static const int maxItems = 12;

  @override
  List<String> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    final List<Object?>? stored = storage.getJsonList(
      StorageKeys.recentlyViewed,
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

  /// Records [productId] as the most recently viewed product.
  void record(String productId) {
    if (productId.isEmpty) return;
    final List<String> next = <String>[
      productId,
      ...state.where((String id) => id != productId),
    ].take(maxItems).toList(growable: false);
    if (_sameOrder(next, state)) return;
    state = List<String>.unmodifiable(next);
    unawaited(
      ref
          .read(storageServiceProvider)
          .setJson(StorageKeys.recentlyViewed, next),
    );
  }

  /// Clears browsing history.
  void clear() {
    if (state.isEmpty) return;
    state = const <String>[];
    unawaited(
      ref
          .read(storageServiceProvider)
          .setJson(StorageKeys.recentlyViewed, const <String>[]),
    );
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Recently viewed product ids, newest first.
final recentlyViewedControllerProvider =
    NotifierProvider<RecentlyViewedController, List<String>>(
      RecentlyViewedController.new,
    );

/// Recently viewed ids resolved against the live catalog.
final recentlyViewedProductsProvider = FutureProvider<List<Product>>((
  Ref ref,
) async {
  final List<String> ids = ref.watch(recentlyViewedControllerProvider);
  if (ids.isEmpty) return const <Product>[];
  final Result<List<Product>> result = await ref
      .watch(catalogRepositoryProvider)
      .getProductsByIds(ids);
  return result.dataOrNull ?? const <Product>[];
});
