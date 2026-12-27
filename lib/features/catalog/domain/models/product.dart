import 'product_review.dart';

/// A product listed in the ShopZone catalog.
///
/// The model is immutable and carries everything the storefront needs to
/// display, filter, sort and sell an item. It contains no Flutter imports so
/// it can be shared by data, domain and presentation layers.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.categoryId,
    required this.subcategory,
    required this.description,
    required this.features,
    required this.price,
    this.listPrice,
    required this.rating,
    required this.reviewCount,
    required this.imageUrls,
    required this.stock,
    required this.createdAt,
    this.soldCount = 0,
    this.tags = const <String>[],
    this.specs = const <String, String>{},
    this.reviews = const <ProductReview>[],
  });

  /// Unique product identifier used in routes, cart lines and orders.
  final String id;

  /// Full product title shown on cards and details pages.
  final String title;

  /// Brand or manufacturer name.
  final String brand;

  /// Owning department id, matching a `ProductCategory.id`.
  final String categoryId;

  /// Finer product grouping inside the department, e.g. `Headphones`.
  final String subcategory;

  /// Marketing description shown on the product details page.
  final String description;

  /// Key selling points listed under "About this item".
  final List<String> features;

  /// Current selling price in USD.
  final double price;

  /// List price before any discount, when the item is on sale.
  final double? listPrice;

  /// Average customer rating between 0 and 5.
  final double rating;

  /// Total number of customer ratings.
  final int reviewCount;

  /// Gallery image URLs; the first image is the primary card image.
  final List<String> imageUrls;

  /// Units available in the warehouse.
  final int stock;

  /// When the product was added to the catalog.
  final DateTime createdAt;

  /// Units sold to date, used to rank best sellers.
  final int soldCount;

  /// Extra search keywords (synonyms, use cases) for mock search.
  final List<String> tags;

  /// Specification table rows shown on the details page.
  final Map<String, String> specs;

  /// Highlighted customer reviews shown on the details page.
  final List<ProductReview> reviews;

  /// Primary image, or an empty string when the product has no images.
  String get imageUrl => imageUrls.isEmpty ? '' : imageUrls.first;

  /// Whether [listPrice] is a genuine higher compare-at price.
  bool get isOnSale => listPrice != null && listPrice! > price;

  /// Rounded percentage saved against [listPrice], or `0`.
  int get discountPercent {
    if (!isOnSale) return 0;
    return (((listPrice! - price) / listPrice!) * 100).round();
  }

  /// Absolute amount saved against [listPrice], or `0`.
  double get savings => isOnSale ? listPrice! - price : 0;

  /// Whether at least one unit can be purchased.
  bool get inStock => stock > 0;

  /// Whether stock is running low enough to show urgency copy.
  bool get isLowStock => stock > 0 && stock <= 5;

  /// Maximum units a shopper may order of this product.
  int get maxOrderQuantity => stock <= 0 ? 0 : (stock < 10 ? stock : 10);

  /// Decodes a product payload from the REST API or mock dataset.
  factory Product.fromJson(Object? json) {
    final Map<String, Object?> map = json is Map<String, Object?>
        ? json
        : (json is Map<Object?, Object?>
              ? json.cast<String, Object?>()
              : const <String, Object?>{});

    final Object? rawImages = map['imageUrls'];
    final List<String> images = rawImages is List<Object?>
        ? rawImages.whereType<String>().toList(growable: false)
        : const <String>[];

    final Object? rawFeatures = map['features'];
    final List<String> features = rawFeatures is List<Object?>
        ? rawFeatures.whereType<String>().toList(growable: false)
        : const <String>[];

    final Object? rawTags = map['tags'];
    final List<String> tags = rawTags is List<Object?>
        ? rawTags.whereType<String>().toList(growable: false)
        : const <String>[];

    final Map<String, String> specs = <String, String>{};
    final Object? rawSpecs = map['specs'];
    if (rawSpecs is Map<Object?, Object?>) {
      rawSpecs.forEach((Object? key, Object? value) {
        if (key is String && value != null) specs[key] = value.toString();
      });
    }

    final Object? rawReviews = map['reviews'];
    final List<ProductReview> reviews = rawReviews is List<Object?>
        ? rawReviews.map(ProductReview.fromJson).toList(growable: false)
        : const <ProductReview>[];

    return Product(
      id: map['id'] is String ? map['id']! as String : '',
      title: map['title'] is String ? map['title']! as String : '',
      brand: map['brand'] is String ? map['brand']! as String : '',
      categoryId: map['categoryId'] is String
          ? map['categoryId']! as String
          : '',
      subcategory: map['subcategory'] is String
          ? map['subcategory']! as String
          : '',
      description: map['description'] is String
          ? map['description']! as String
          : '',
      features: features,
      price: _toDouble(map['price']),
      listPrice: map['listPrice'] == null ? null : _toDouble(map['listPrice']),
      rating: _toDouble(map['rating']).clamp(0, 5),
      reviewCount: _toInt(map['reviewCount']),
      imageUrls: images,
      stock: _toInt(map['stock']),
      createdAt:
          DateTime.tryParse(
            map['createdAt'] is String ? map['createdAt']! as String : '',
          ) ??
          DateTime.utc(2025, 1, 1),
      soldCount: _toInt(map['soldCount']),
      tags: tags,
      specs: specs,
      reviews: reviews,
    );
  }

  /// Serialises the product for storage and API payloads.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'brand': brand,
      'categoryId': categoryId,
      'subcategory': subcategory,
      'description': description,
      'features': features,
      'price': price,
      'listPrice': listPrice,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrls': imageUrls,
      'stock': stock,
      'createdAt': createdAt.toIso8601String(),
      'soldCount': soldCount,
      'tags': tags,
      'specs': specs,
      'reviews': reviews
          .map((ProductReview review) => review.toJson())
          .toList(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product($id)';
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
