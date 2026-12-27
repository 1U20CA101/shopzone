import 'product.dart';

/// Sort orders available on listing, search and collection pages.
enum ProductSort {
  /// Default blended relevance ranking.
  featured('Featured', 'featured'),

  /// Best selling items first.
  bestSelling('Best Sellers', 'best_selling'),

  /// Lowest price first.
  priceLowToHigh('Price: Low to High', 'price_asc'),

  /// Highest price first.
  priceHighToLow('Price: High to Low', 'price_desc'),

  /// Highest customer rating first.
  topRated('Avg. Customer Review', 'rating_desc'),

  /// Most recently added first.
  newest('Newest Arrivals', 'newest'),

  /// Largest discount percentage first.
  biggestDiscount('Biggest Discount', 'discount_desc');

  const ProductSort(this.label, this.apiValue);

  /// Menu label shown to shoppers.
  final String label;

  /// Wire value sent to the REST API.
  final String apiValue;
}

/// Immutable description of a catalog query: search text, filters, sorting
/// and pagination.
///
/// The same object is sent to the backend by the remote data source and
/// evaluated locally by the mock data source, so switching to a real API does
/// not change any presentation code.
class ProductQuery {
  const ProductQuery({
    this.search,
    this.categoryId,
    this.brands = const <String>{},
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.onSaleOnly = false,
    this.inStockOnly = false,
    this.sort = ProductSort.featured,
    this.page = 1,
    this.pageSize = 12,
  });

  /// Free-text search across titles, brands, categories and tags.
  final String? search;

  /// Restricts results to a single department.
  final String? categoryId;

  /// Restricts results to the selected brands.
  final Set<String> brands;

  /// Inclusive lower price bound.
  final double? minPrice;

  /// Inclusive upper price bound.
  final double? maxPrice;

  /// Minimum average star rating (for example `4` for 4 stars & up).
  final double? minRating;

  /// When true only discounted products are returned.
  final bool onSaleOnly;

  /// When true only in-stock products are returned.
  final bool inStockOnly;

  /// Sort order applied to the results.
  final ProductSort sort;

  /// 1-based page number.
  final int page;

  /// Maximum number of items per page.
  final int pageSize;

  /// Search text trimmed for matching; empty searches match everything.
  String get normalizedSearch => (search ?? '').trim().toLowerCase();

  /// Whether any narrowing filter (besides search, category and sort) is set.
  bool get hasActiveFilters =>
      brands.isNotEmpty ||
      minPrice != null ||
      maxPrice != null ||
      (minRating ?? 0) > 0 ||
      onSaleOnly ||
      inStockOnly;

  /// Number of active narrowing filters, shown on the mobile filter button.
  int get activeFilterCount {
    int count = 0;
    if (brands.isNotEmpty) count++;
    if (minPrice != null || maxPrice != null) count++;
    if ((minRating ?? 0) > 0) count++;
    if (onSaleOnly) count++;
    if (inStockOnly) count++;
    return count;
  }

  /// Returns a copy with the supplied fields replaced.
  ///
  /// Changing any filter or sort resets [page] to 1 unless [page] is given
  /// explicitly, so callers never fetch a page past the new result set.
  ProductQuery copyWith({
    Object? search = _unset,
    Object? categoryId = _unset,
    Set<String>? brands,
    Object? minPrice = _unset,
    Object? maxPrice = _unset,
    Object? minRating = _unset,
    bool? onSaleOnly,
    bool? inStockOnly,
    ProductSort? sort,
    int? page,
    int? pageSize,
  }) {
    final bool resetsPage =
        brands != null ||
        minPrice != _unset ||
        maxPrice != _unset ||
        minRating != _unset ||
        onSaleOnly != null ||
        inStockOnly != null ||
        sort != null ||
        search != _unset ||
        categoryId != _unset;
    return ProductQuery(
      search: identical(search, _unset) ? this.search : search as String?,
      categoryId: identical(categoryId, _unset)
          ? this.categoryId
          : categoryId as String?,
      brands: brands ?? this.brands,
      minPrice: identical(minPrice, _unset)
          ? this.minPrice
          : minPrice as double?,
      maxPrice: identical(maxPrice, _unset)
          ? this.maxPrice
          : maxPrice as double?,
      minRating: identical(minRating, _unset)
          ? this.minRating
          : minRating as double?,
      onSaleOnly: onSaleOnly ?? this.onSaleOnly,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      sort: sort ?? this.sort,
      page: page ?? (resetsPage ? 1 : this.page),
      pageSize: pageSize ?? this.pageSize,
    );
  }

  /// Clears every narrowing filter while keeping search, category and sort.
  ProductQuery clearFilters() {
    return ProductQuery(
      search: search,
      categoryId: categoryId,
      sort: sort,
      page: 1,
      pageSize: pageSize,
    );
  }

  /// Encodes the query for the REST API.
  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> parameters = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
      'sort': sort.apiValue,
    };
    final String term = (search ?? '').trim();
    if (term.isNotEmpty) parameters['q'] = term;
    if (categoryId != null && categoryId!.isNotEmpty) {
      parameters['category'] = categoryId;
    }
    if (brands.isNotEmpty) {
      final List<String> sorted = brands.toList()..sort();
      parameters['brand'] = sorted.join(',');
    }
    if (minPrice != null) parameters['minPrice'] = minPrice;
    if (maxPrice != null) parameters['maxPrice'] = maxPrice;
    if (minRating != null) parameters['minRating'] = minRating;
    if (onSaleOnly) parameters['onSale'] = true;
    if (inStockOnly) parameters['inStock'] = true;
    return parameters;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ProductQuery &&
            other.search == search &&
            other.categoryId == categoryId &&
            _sameSet(other.brands, brands) &&
            other.minPrice == minPrice &&
            other.maxPrice == maxPrice &&
            other.minRating == minRating &&
            other.onSaleOnly == onSaleOnly &&
            other.inStockOnly == inStockOnly &&
            other.sort == sort &&
            other.page == page &&
            other.pageSize == pageSize);
  }

  @override
  int get hashCode => Object.hash(
    search,
    categoryId,
    Object.hashAllUnordered(brands),
    minPrice,
    maxPrice,
    minRating,
    onSaleOnly,
    inStockOnly,
    sort,
    page,
    pageSize,
  );

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  static const Object _unset = Object();
}

/// Facet values available for the current search scope.
///
/// Facets are computed before brand, price and rating filters are applied so
/// shoppers can always see (and switch to) every option in their department.
class ProductFacets {
  const ProductFacets({
    required this.brands,
    required this.categoryIds,
    required this.minPrice,
    required this.maxPrice,
  });

  /// Brands available in the current scope, alphabetically sorted.
  final List<String> brands;

  /// Department ids available in the current scope.
  final List<String> categoryIds;

  /// Lowest product price in the current scope.
  final double minPrice;

  /// Highest product price in the current scope.
  final double maxPrice;

  /// Empty facets used when no products match the search scope.
  static const ProductFacets empty = ProductFacets(
    brands: <String>[],
    categoryIds: <String>[],
    minPrice: 0,
    maxPrice: 0,
  );

  /// Whether there is a meaningful price range to slide between.
  bool get hasPriceRange => maxPrice > minPrice;
}

/// One page of catalog results together with paging metadata and facets.
class ProductPage {
  const ProductPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.facets,
  });

  /// Products on this page, in the requested sort order.
  final List<Product> items;

  /// Total number of products matching the query across all pages.
  final int total;

  /// 1-based page number of this result page.
  final int page;

  /// Maximum items per page.
  final int pageSize;

  /// Filter options valid for the current search scope.
  final ProductFacets facets;

  /// Whether another page can be fetched after this one.
  bool get hasMore => page * pageSize < total;

  /// Total number of pages, at least 1 when there are results.
  int get totalPages => total == 0 ? 0 : ((total - 1) ~/ pageSize) + 1;

  /// Empty first page, used to reset results before a new query loads.
  static const ProductPage empty = ProductPage(
    items: <Product>[],
    total: 0,
    page: 1,
    pageSize: 12,
    facets: ProductFacets.empty,
  );

  /// Decodes a paged result from the REST API.
  factory ProductPage.fromJson(Object? json) {
    final Map<String, Object?> map = json is Map<String, Object?>
        ? json
        : (json is Map<Object?, Object?>
              ? json.cast<String, Object?>()
              : const <String, Object?>{});
    final Object? rawItems = map['items'];
    final List<Product> items = rawItems is List<Object?>
        ? rawItems.map(Product.fromJson).toList(growable: false)
        : const <Product>[];
    final Object? rawFacets = map['facets'];
    final Map<String, Object?> facetMap = rawFacets is Map<String, Object?>
        ? rawFacets
        : const <String, Object?>{};
    final Object? rawBrands = facetMap['brands'];
    final Object? rawCategories = facetMap['categoryIds'];
    return ProductPage(
      items: items,
      total: map['total'] is num
          ? (map['total']! as num).round()
          : items.length,
      page: map['page'] is num ? (map['page']! as num).round() : 1,
      pageSize: map['pageSize'] is num ? (map['pageSize']! as num).round() : 12,
      facets: ProductFacets(
        brands: rawBrands is List<Object?>
            ? rawBrands.whereType<String>().toList(growable: false)
            : const <String>[],
        categoryIds: rawCategories is List<Object?>
            ? rawCategories.whereType<String>().toList(growable: false)
            : const <String>[],
        minPrice: facetMap['minPrice'] is num
            ? (facetMap['minPrice']! as num).toDouble()
            : 0,
        maxPrice: facetMap['maxPrice'] is num
            ? (facetMap['maxPrice']! as num).toDouble()
            : 0,
      ),
    );
  }

  /// Serialises the page for API payloads.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'items': items.map((Product product) => product.toJson()).toList(),
      'total': total,
      'page': page,
      'pageSize': pageSize,
      'facets': <String, Object?>{
        'brands': facets.brands,
        'categoryIds': facets.categoryIds,
        'minPrice': facets.minPrice,
        'maxPrice': facets.maxPrice,
      },
    };
  }
}
