import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/storage/storage_service.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/cart_summary.dart';

/// Shopping cart state persisted on the device.
///
/// State updates are synchronous so badges and buttons react instantly, while
/// the write to [StorageService] happens in the background.
class CartController extends Notifier<List<CartLine>> {
  /// Hard cap on units per line, matching the product details selector.
  static const int maxQuantityPerLine = 10;

  @override
  List<CartLine> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    final List<Object?>? stored = storage.getJsonList(StorageKeys.cartItems);
    if (stored == null) return const <CartLine>[];

    final List<CartLine> lines = <CartLine>[];
    for (final Object? raw in stored) {
      final CartLine? line = CartLine.tryParse(raw);
      if (line == null) continue;
      final int index = lines.indexWhere(
        (CartLine existing) => existing.productId == line.productId,
      );
      if (index >= 0) {
        lines[index] = lines[index].copyWith(
          quantity: (lines[index].quantity + line.quantity).clamp(
            1,
            maxQuantityPerLine,
          ),
        );
      } else {
        lines.add(
          line.copyWith(quantity: line.quantity.clamp(1, maxQuantityPerLine)),
        );
      }
    }
    return List<CartLine>.unmodifiable(lines);
  }

  /// Adds [quantity] units of [productId], clamping the line at [maxQuantity].
  void add(
    String productId, {
    int quantity = 1,
    int maxQuantity = maxQuantityPerLine,
  }) {
    if (quantity < 1) return;
    final int cap = maxQuantity.clamp(1, maxQuantityPerLine);
    final List<CartLine> next = List<CartLine>.of(state);
    final int index = next.indexWhere(
      (CartLine line) => line.productId == productId,
    );
    if (index >= 0) {
      final CartLine existing = next[index];
      if (existing.quantity >= cap) return;
      next[index] = existing.copyWith(
        quantity: (existing.quantity + quantity).clamp(1, cap),
      );
    } else {
      next.insert(
        0,
        CartLine(productId: productId, quantity: quantity.clamp(1, cap)),
      );
    }
    _commit(next);
  }

  /// Sets the exact quantity of [productId]; values below 1 remove the line.
  void setQuantity(
    String productId,
    int quantity, {
    int maxQuantity = maxQuantityPerLine,
  }) {
    if (quantity < 1) {
      remove(productId);
      return;
    }
    final int cap = maxQuantity.clamp(1, maxQuantityPerLine);
    final List<CartLine> next = <CartLine>[
      for (final CartLine line in state)
        if (line.productId == productId)
          line.copyWith(quantity: quantity.clamp(1, cap))
        else
          line,
    ];
    _commit(next);
  }

  /// Removes [productId] from the cart.
  void remove(String productId) {
    final List<CartLine> next = state
        .where((CartLine line) => line.productId != productId)
        .toList();
    if (next.length == state.length) return;
    _commit(next);
  }

  /// Empties the cart, for example after an order is placed.
  void clear() {
    if (state.isEmpty) return;
    _commit(const <CartLine>[]);
  }

  void _commit(List<CartLine> lines) {
    state = List<CartLine>.unmodifiable(lines);
    unawaited(
      ref
          .read(storageServiceProvider)
          .setJson(
            StorageKeys.cartItems,
            lines.map((CartLine line) => line.toJson()).toList(),
          ),
    );
  }
}

/// The persisted shopping cart lines, newest first.
final cartControllerProvider = NotifierProvider<CartController, List<CartLine>>(
  CartController.new,
);

/// Total units in the cart, shown on the header badge.
///
/// Uses the persisted lines so badges update instantly, unless the resolved
/// entries describe exactly the same lines (same products, same quantities),
/// in which case their units are used. That keeps the badge in step after
/// stale lines that no longer exist in the catalog are pruned.
final cartItemCountProvider = Provider<int>((Ref ref) {
  final List<CartLine> lines = ref.watch(cartControllerProvider);
  final List<CartEntry>? entries = ref.watch(cartEntriesProvider).value;
  if (entries != null && entries.length == lines.length) {
    bool matches = true;
    for (int i = 0; i < lines.length; i++) {
      if (entries[i].product.id != lines[i].productId ||
          entries[i].quantity != lines[i].quantity) {
        matches = false;
        break;
      }
    }
    if (matches) {
      return entries.fold<int>(
        0,
        (int total, CartEntry e) => total + e.quantity,
      );
    }
  }
  return lines.fold<int>(
    0,
    (int total, CartLine line) => total + line.quantity,
  );
});

/// A cart line resolved against the live catalog.
class CartEntry {
  const CartEntry({required this.line, required this.product});

  /// Persisted line (product id and quantity).
  final CartLine line;

  /// Current product data for the line.
  final Product product;

  /// Units in this line.
  int get quantity => line.quantity;

  /// Price of one unit.
  double get unitPrice => product.price;

  /// Price multiplied by quantity.
  double get lineTotal => product.price * line.quantity;
}

/// Cart lines resolved with current product data, in cart order.
final cartEntriesProvider = FutureProvider<List<CartEntry>>((Ref ref) async {
  final List<CartLine> lines = ref.watch(cartControllerProvider);
  if (lines.isEmpty) return const <CartEntry>[];

  final Result<List<Product>> result = await ref
      .watch(catalogRepositoryProvider)
      .getProductsByIds(
        lines.map((CartLine line) => line.productId).toList(growable: false),
      );
  final List<Product> products = result.dataOrNull ?? const <Product>[];
  final Map<String, Product> byId = <String, Product>{
    for (final Product product in products) product.id: product,
  };
  if (result.isSuccess) {
    // Drop stored lines whose product is no longer in the catalog so the
    // badge, storage and page never disagree about what is in the cart.
    final List<String> staleIds = <String>[
      for (final CartLine line in lines)
        if (!byId.containsKey(line.productId)) line.productId,
    ];
    if (staleIds.isNotEmpty) {
      final CartController controller = ref.read(
        cartControllerProvider.notifier,
      );
      scheduleMicrotask(() {
        for (final String id in staleIds) {
          controller.remove(id);
        }
      });
    }
  }
  return <CartEntry>[
    for (final CartLine line in lines)
      if (byId[line.productId] != null)
        CartEntry(line: line, product: byId[line.productId]!),
  ];
});

/// Sum of all cart line totals using current prices.
final cartSubtotalProvider = Provider<double>((Ref ref) {
  final List<CartEntry> entries =
      ref.watch(cartEntriesProvider).value ?? const <CartEntry>[];
  return entries.fold<double>(
    0,
    (double sum, CartEntry e) => sum + e.lineTotal,
  );
});

/// Order totals, savings and delivery progress derived from the cart lines.
final cartSummaryProvider = Provider<CartSummary>((Ref ref) {
  final List<CartEntry> entries =
      ref.watch(cartEntriesProvider).value ?? const <CartEntry>[];
  if (entries.isEmpty) return CartSummary.empty;

  int itemCount = 0;
  double subtotal = 0;
  double savings = 0;
  for (final CartEntry entry in entries) {
    itemCount += entry.quantity;
    subtotal += entry.lineTotal;
    savings += entry.product.savings * entry.quantity;
  }
  final double shipping = subtotal >= CartSummary.freeShippingThreshold
      ? 0
      : CartSummary.standardShipping;
  return CartSummary(
    itemCount: itemCount,
    lineCount: entries.length,
    subtotal: subtotal,
    savings: savings,
    shipping: shipping,
  );
});
