/// Totals and delivery progress for the current shopping cart.
///
/// Pricing rules live on this model so widgets only present numbers and labels
/// produced by the cart feature.
class CartSummary {
  const CartSummary({
    required this.itemCount,
    required this.lineCount,
    required this.subtotal,
    required this.savings,
    required this.shipping,
  });

  /// Subtotal at or above which standard delivery is free.
  static const double freeShippingThreshold = 35;

  /// Flat delivery fee applied below [freeShippingThreshold].
  static const double standardShipping = 5.99;

  /// Empty cart totals.
  static const CartSummary empty = CartSummary(
    itemCount: 0,
    lineCount: 0,
    subtotal: 0,
    savings: 0,
    shipping: 0,
  );

  /// Total units across every cart line.
  final int itemCount;

  /// Number of distinct products in the cart.
  final int lineCount;

  /// Sum of line totals at current selling prices.
  final double subtotal;

  /// Total amount saved against list prices.
  final double savings;

  /// Delivery fee for this order, or `0` when delivery is free.
  final double shipping;

  /// Amount payable for the order, excluding tax.
  double get total => subtotal + shipping;

  /// Whether the cart has no items.
  bool get isEmpty => itemCount == 0;

  /// Whether the order qualifies for free standard delivery.
  bool get hasFreeShipping => !isEmpty && subtotal >= freeShippingThreshold;

  /// How much more the shopper needs to spend for free delivery.
  double get amountForFreeShipping =>
      hasFreeShipping || isEmpty ? 0 : freeShippingThreshold - subtotal;

  /// Progress from `0` to `1` towards the free-delivery threshold.
  double get freeShippingProgress =>
      isEmpty ? 0 : (subtotal / freeShippingThreshold).clamp(0.0, 1.0);
}
