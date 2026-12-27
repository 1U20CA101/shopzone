import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/mock_catalog_data.dart';

/// Catalog repository backed by the bundled ShopZone dataset.
///
/// It evaluates search, filters, sorting, pagination and facets locally using
/// the same [ProductQuery] contract the REST API exposes, so the presentation
/// layer behaves identically in mock and remote mode.
class MockCatalogRepository implements CatalogRepository {
  const MockCatalogRepository({
    this.latency = const Duration(milliseconds: 140),
  });

  /// Simulated network latency so loading skeletons are exercised in mock mode.
  final Duration latency;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);

  @override
  Future<Result<List<ProductCategory>>> getCategories() async {
    await _wait();
    return Success<List<ProductCategory>>(
      List<ProductCategory>.unmodifiable(mockCatalogCategories),
    );
  }

  @override
  Future<Result<ProductCategory>> getCategoryById(String id) async {
    await _wait();
    for (final ProductCategory category in mockCatalogCategories) {
      if (category.id == id) return Success<ProductCategory>(category);
    }
    return const FailureResult<ProductCategory>(
      ServerFailure('We could not find that department.', 'not_found'),
    );
  }

  @override
  Future<Result<ProductPage>> queryProducts(ProductQuery query) async {
    await _wait();
    final List<Product> scope = _scope(query);
    final List<Product> matches = _applyFilters(scope, query);
    final List<Product> sorted = List<Product>.of(matches)
      ..sort(_comparatorFor(query.sort));

    final int pageSize = query.pageSize.clamp(1, 60);
    final int page = query.page < 1 ? 1 : query.page;
    final int start = (page - 1) * pageSize;
    final List<Product> items = start >= sorted.length
        ? const <Product>[]
        : sorted.skip(start).take(pageSize).toList(growable: false);

    return Success<ProductPage>(
      ProductPage(
        items: items,
        total: sorted.length,
        page: page,
        pageSize: pageSize,
        facets: _facetsFor(scope),
      ),
    );
  }

  @override
  Future<Result<Product>> getProductById(String id) async {
    await _wait();
    for (final Product product in mockCatalogProducts) {
      if (product.id == id) return Success<Product>(product);
    }
    return const FailureResult<Product>(
      ServerFailure('We could not find that product.', 'not_found'),
    );
  }

  @override
  Future<Result<List<Product>>> getProductsByIds(List<String> ids) async {
    await _wait();
    if (ids.isEmpty) return const Success<List<Product>>(<Product>[]);
    final Map<String, Product> byId = <String, Product>{
      for (final Product product in mockCatalogProducts) product.id: product,
    };
    final List<Product> resolved = <Product>[
      for (final String id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    return Success<List<Product>>(List<Product>.unmodifiable(resolved));
  }

  @override
  Future<Result<List<Product>>> getRelatedProducts(
    String productId, {
    int limit = 8,
  }) async {
    await _wait();
    Product? source;
    for (final Product product in mockCatalogProducts) {
      if (product.id == productId) {
        source = product;
        break;
      }
    }
    if (source == null) {
      return const FailureResult<List<Product>>(
        ServerFailure('We could not find that product.', 'not_found'),
      );
    }

    final List<Product> ranked =
        mockCatalogProducts
            .where((Product product) => product.id != source!.id)
            .toList()
          ..sort((Product a, Product b) {
            final int scoreA = _relatedScore(source!, a);
            final int scoreB = _relatedScore(source, b);
            if (scoreA != scoreB) return scoreB.compareTo(scoreA);
            final int rating = b.rating.compareTo(a.rating);
            if (rating != 0) return rating;
            return a.id.compareTo(b.id);
          });

    return Success<List<Product>>(
      List<Product>.unmodifiable(ranked.take(limit.clamp(1, 24))),
    );
  }

  static int _relatedScore(Product source, Product candidate) {
    int score = 0;
    if (candidate.categoryId == source.categoryId) score += 100;
    if (candidate.subcategory == source.subcategory) score += 40;
    if (candidate.brand == source.brand) score += 60;
    if (candidate.isOnSale) score += 5;
    return score;
  }

  List<Product> _scope(ProductQuery query) {
    final String? categoryId = query.categoryId;
    final List<String> tokens = query.normalizedSearch
        .split(RegExp(r'\s+'))
        .where((String token) => token.isNotEmpty)
        .toList(growable: false);
    final Map<String, String> categoryNames = <String, String>{
      for (final ProductCategory category in mockCatalogCategories)
        category.id: category.name.toLowerCase(),
    };

    return mockCatalogProducts
        .where((Product product) {
          if (categoryId != null &&
              categoryId.isNotEmpty &&
              product.categoryId != categoryId) {
            return false;
          }
          if (tokens.isEmpty) return true;
          final String haystack = <String>[
            product.title,
            product.brand,
            product.subcategory,
            categoryNames[product.categoryId] ?? '',
            product.tags.join(' '),
          ].join(' ').toLowerCase();
          return tokens.every(haystack.contains);
        })
        .toList(growable: false);
  }

  List<Product> _applyFilters(List<Product> scope, ProductQuery query) {
    final double? minPrice = query.minPrice;
    final double? maxPrice = query.maxPrice;
    final double? minRating = query.minRating;
    final String? categoryId = query.categoryId;
    return scope
        .where((Product product) {
          // Category is handled by [_scope] for facets, but a collection page can
          // also pin a category without excluding it from facet discovery.
          if (categoryId != null &&
              categoryId.isNotEmpty &&
              product.categoryId != categoryId) {
            return false;
          }
          if (query.brands.isNotEmpty &&
              !query.brands.contains(product.brand)) {
            return false;
          }
          if (minPrice != null && product.price < minPrice) return false;
          if (maxPrice != null && product.price > maxPrice) return false;
          if (minRating != null &&
              minRating > 0 &&
              product.rating < minRating) {
            return false;
          }
          if (query.onSaleOnly && !product.isOnSale) return false;
          if (query.inStockOnly && !product.inStock) return false;
          return true;
        })
        .toList(growable: false);
  }

  ProductFacets _facetsFor(List<Product> scope) {
    if (scope.isEmpty) return ProductFacets.empty;
    final Set<String> brands = <String>{};
    final Set<String> categories = <String>{};
    double minPrice = scope.first.price;
    double maxPrice = scope.first.price;
    for (final Product product in scope) {
      brands.add(product.brand);
      categories.add(product.categoryId);
      if (product.price < minPrice) minPrice = product.price;
      if (product.price > maxPrice) maxPrice = product.price;
    }
    final List<String> sortedBrands = brands.toList()..sort();
    // Keep category facets in the storefront's department order.
    final List<String> orderedCategories = <String>[
      for (final ProductCategory category in mockCatalogCategories)
        if (categories.contains(category.id)) category.id,
    ];
    return ProductFacets(
      brands: List<String>.unmodifiable(sortedBrands),
      categoryIds: List<String>.unmodifiable(orderedCategories),
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  }

  Comparator<Product> _comparatorFor(ProductSort sort) {
    switch (sort) {
      case ProductSort.featured:
        return (Product a, Product b) {
          final int score = _featuredScore(b).compareTo(_featuredScore(a));
          return score != 0 ? score : a.id.compareTo(b.id);
        };
      case ProductSort.bestSelling:
        return (Product a, Product b) {
          final int sold = b.soldCount.compareTo(a.soldCount);
          if (sold != 0) return sold;
          final int rating = b.rating.compareTo(a.rating);
          return rating != 0 ? rating : a.id.compareTo(b.id);
        };
      case ProductSort.priceLowToHigh:
        return (Product a, Product b) {
          final int price = a.price.compareTo(b.price);
          return price != 0 ? price : a.id.compareTo(b.id);
        };
      case ProductSort.priceHighToLow:
        return (Product a, Product b) {
          final int price = b.price.compareTo(a.price);
          return price != 0 ? price : a.id.compareTo(b.id);
        };
      case ProductSort.topRated:
        return (Product a, Product b) {
          final int rating = b.rating.compareTo(a.rating);
          if (rating != 0) return rating;
          final int reviews = b.reviewCount.compareTo(a.reviewCount);
          return reviews != 0 ? reviews : a.id.compareTo(b.id);
        };
      case ProductSort.newest:
        return (Product a, Product b) {
          final int created = b.createdAt.compareTo(a.createdAt);
          return created != 0 ? created : a.id.compareTo(b.id);
        };
      case ProductSort.biggestDiscount:
        return (Product a, Product b) {
          final int discount = b.discountPercent.compareTo(a.discountPercent);
          if (discount != 0) return discount;
          final int savings = b.savings.compareTo(a.savings);
          return savings != 0 ? savings : a.id.compareTo(b.id);
        };
    }
  }

  double _featuredScore(Product product) {
    return product.rating * 12 +
        (product.soldCount / 40).clamp(0, 30) +
        (product.isOnSale ? 8 : 0);
  }
}
