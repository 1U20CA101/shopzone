/// One product line stored in the shopping cart.
///
/// Only the product id and quantity are persisted; product details are always
/// resolved from the catalog so prices and stock stay current.
class CartLine {
  const CartLine({required this.productId, required this.quantity});

  /// Identifier of the product in the cart.
  final String productId;

  /// Units of the product in the cart.
  final int quantity;

  /// Returns a copy with a new [quantity].
  CartLine copyWith({int? quantity}) {
    return CartLine(productId: productId, quantity: quantity ?? this.quantity);
  }

  /// Serialises the line for storage.
  Map<String, Object?> toJson() {
    return <String, Object?>{'productId': productId, 'quantity': quantity};
  }

  /// Parses a stored line, returning `null` for malformed entries.
  static CartLine? tryParse(Object? json) {
    if (json is! Map<Object?, Object?>) return null;
    final Object? id = json['productId'];
    final Object? quantity = json['quantity'];
    if (id is! String || id.trim().isEmpty || quantity is! num) return null;
    final int rounded = quantity.round();
    if (rounded < 1) return null;
    return CartLine(productId: id, quantity: rounded);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartLine &&
          other.productId == productId &&
          other.quantity == quantity);

  @override
  int get hashCode => Object.hash(productId, quantity);

  @override
  String toString() => 'CartLine($productId x$quantity)';
}
