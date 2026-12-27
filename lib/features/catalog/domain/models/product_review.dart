/// A single customer review shown on the product details page.
class ProductReview {
  const ProductReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.title,
    required this.body,
    required this.date,
    this.verifiedPurchase = true,
  });

  /// Unique review identifier.
  final String id;

  /// Display name of the reviewer.
  final String author;

  /// Star rating between 1 and 5.
  final int rating;

  /// Short review headline.
  final String title;

  /// Review body copy.
  final String body;

  /// Date the review was published.
  final DateTime date;

  /// Whether the reviewer bought the product on ShopZone.
  final bool verifiedPurchase;

  /// Decodes a review from a JSON payload.
  factory ProductReview.fromJson(Object? json) {
    final Map<String, Object?> map = json is Map<String, Object?>
        ? json
        : (json is Map<Object?, Object?>
              ? json.cast<String, Object?>()
              : const <String, Object?>{});
    return ProductReview(
      id: map['id'] is String ? map['id']! as String : '',
      author: map['author'] is String
          ? map['author']! as String
          : 'ShopZone shopper',
      rating: map['rating'] is num ? (map['rating']! as num).round() : 5,
      title: map['title'] is String ? map['title']! as String : '',
      body: map['body'] is String ? map['body']! as String : '',
      date:
          DateTime.tryParse(
            map['date'] is String ? map['date']! as String : '',
          ) ??
          DateTime.utc(2025, 1, 1),
      verifiedPurchase: map['verifiedPurchase'] is bool
          ? map['verifiedPurchase']! as bool
          : true,
    );
  }

  /// Serialises the review for storage or API payloads.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'author': author,
      'rating': rating,
      'title': title,
      'body': body,
      'date': date.toIso8601String(),
      'verifiedPurchase': verifiedPurchase,
    };
  }
}
