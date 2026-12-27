import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../../navigation/domain/models/nav_department.dart';

/// Catalog repository backed by the ShopZone REST API.
///
/// Active when `USE_MOCK_DATA` is false. Every call is delegated to
/// [ApiClient], which converts transport and parsing problems into typed
/// failures.
class RemoteCatalogRepository implements CatalogRepository {
  const RemoteCatalogRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<ProductCategory>>> getCategories() {
    return _client.get<List<ProductCategory>>(
      '/categories',
      decoder: (Object? json) {
        final List<Object?> list = json is List<Object?>
            ? json
            : const <Object?>[];
        return list
            .map(
              (Object? item) => ProductCategory.fromJson(
                item,
                fallbackIcon: navDepartmentById(
                  item is Map<String, Object?> ? '${item['id']}' : '',
                )?.icon,
              ),
            )
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Result<ProductCategory>> getCategoryById(String id) {
    return _client.get<ProductCategory>(
      '/categories/$id',
      decoder: ProductCategory.fromJson,
    );
  }

  @override
  Future<Result<ProductPage>> queryProducts(ProductQuery query) {
    return _client.get<ProductPage>(
      '/products',
      queryParameters: query.toQueryParameters(),
      decoder: ProductPage.fromJson,
    );
  }

  @override
  Future<Result<Product>> getProductById(String id) {
    return _client.get<Product>('/products/$id', decoder: Product.fromJson);
  }

  @override
  Future<Result<List<Product>>> getProductsByIds(List<String> ids) async {
    if (ids.isEmpty) return const Success<List<Product>>(<Product>[]);
    final List<Product> products = <Product>[];
    for (final String id in ids) {
      final Result<Product> result = await getProductById(id);
      final Product? product = result.dataOrNull;
      if (product != null) products.add(product);
    }
    return Success<List<Product>>(List<Product>.unmodifiable(products));
  }

  @override
  Future<Result<List<Product>>> getRelatedProducts(
    String productId, {
    int limit = 8,
  }) {
    return _client.get<List<Product>>(
      '/products/$productId/related',
      queryParameters: <String, dynamic>{'limit': limit},
      decoder: (Object? json) {
        final List<Object?> list = json is List<Object?>
            ? json
            : const <Object?>[];
        return list.map(Product.fromJson).toList(growable: false);
      },
    );
  }
}

/// Fallback failure for remote calls that return an empty body.
const Failure kNotFoundFailure = ServerFailure(
  'We could not find what you were looking for.',
  'not_found',
);
