import '../../../../core/errors/result.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/product_query.dart';

/// Contract for reading the ShopZone catalog.
///
/// The presentation layer only depends on this interface. Implementations
/// either evaluate the bundled mock dataset or call the REST backend, chosen
/// once in the provider wiring based on `AppConfig.useMockData`.
abstract interface class CatalogRepository {
  /// All shop departments in display order.
  Future<Result<List<ProductCategory>>> getCategories();

  /// A single department by [id], or a not-found failure.
  Future<Result<ProductCategory>> getCategoryById(String id);

  /// Runs a filtered, sorted and paginated product query.
  Future<Result<ProductPage>> queryProducts(ProductQuery query);

  /// A single product by [id], or a not-found failure.
  Future<Result<Product>> getProductById(String id);

  /// Resolves the given [ids] in order, skipping ids that no longer exist.
  Future<Result<List<Product>>> getProductsByIds(List<String> ids);

  /// Products commonly bought with [productId], preferring the same
  /// department and brand.
  Future<Result<List<Product>>> getRelatedProducts(
    String productId, {
    int limit = 8,
  });
}
