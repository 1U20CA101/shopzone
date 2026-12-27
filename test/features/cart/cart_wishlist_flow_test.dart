import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/core/constants/storage_keys.dart';
import 'package:shopzone/core/widgets/shopzone_button.dart';
import 'package:shopzone/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_card.dart';
import 'package:shopzone/features/navigation/presentation/widgets/cart_action.dart';

import '../../helpers/test_app.dart';

const String _teeId = 'loom-cotton-tee-3pack';
const String _teeTitle =
    'Loom & Co. Everyday Cotton Crew Tee, 3-Pack, Regular Fit';
const String _headphonesId = 'sonicwave-h700-headphones';

Finder _inCartAction(String text) {
  return find.descendant(
    of: find.byType(CartAction),
    matching: find.text(text),
  );
}

Finder _cardAddButton(String productId) {
  return find.descendant(
    of: find.byKey(ValueKey<String>(productId)),
    matching: find.widgetWithText(ShopZoneButton, 'Add to cart'),
  );
}

Finder _textInKey(String key) => find.byKey(ValueKey<String>(key));

String _textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(_textInKey(key)).data ?? '';
}

/// Advances the clock past the mock catalog latency and settles animations.
Future<void> _settleCatalog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 220));
  await tester.pumpAndSettle();
}

/// Lets any visible SnackBar time out so no timers remain at teardown.
Future<void> _flushSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

/// Taps a button after scrolling it into view.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

/// Opens the search results for [query] and waits for products to load.
Future<void> _openSearch(
  WidgetTester tester,
  GoRouter router,
  String query,
) async {
  router.go(AppRoutes.searchResults(query: query));
  await _settleCatalog(tester);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'cart page updates quantities, removes with undo, survives restart and '
    'can be cleared',
    (WidgetTester tester) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
      var router = routerOf(tester);

      // Add the tee from its product card on the search results page.
      await _openSearch(tester, router, 'Loom');
      final Finder addTee = _cardAddButton(_teeId);
      expect(addTee, findsOneWidget);
      await _tapVisible(tester, addTee);
      await _settleCatalog(tester);

      expect(find.text('Added to cart'), findsOneWidget);
      expect(_inCartAction('1'), findsOneWidget);
      final List<Object?>? storedCart = jsonDecode(
        preferences.getString(StorageKeys.cartItems)!,
      ) as List<Object?>?;
      expect(storedCart, <Object?>[
        <String, Object?>{'productId': _teeId, 'quantity': 1},
      ]);

      // The SnackBar action opens the real cart page.
      await tester.tap(find.text('View cart'));
      await _settleCatalog(tester);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.cart);
      expect(find.text('Shopping Cart'), findsOneWidget);
      expect(find.text('1 item in your cart'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('cart-item-$_teeId')),
        findsOneWidget,
      );
      expect(find.text(_teeTitle), findsOneWidget);

      // Below the free-delivery threshold: shipping is charged.
      expect(_textOf(tester, 'cart-summary-items'), '\$24.99');
      expect(_textOf(tester, 'cart-summary-delivery'), '\$5.99');
      expect(_textOf(tester, 'cart-summary-total'), '\$30.98');
      expect(
        find.byKey(const ValueKey<String>('cart-free-shipping-progress')),
        findsOneWidget,
      );
      expect(find.text('Add \$10.01 more for FREE delivery.'), findsOneWidget);

      // Increasing the quantity crosses the free-delivery threshold.
      await _tapVisible(tester, _textInKey('cart-increase-$_teeId'));
      await _settleCatalog(tester);
      expect(_inCartAction('2'), findsOneWidget);
      expect(
        find.descendant(
          of: _textInKey('cart-qty-$_teeId'),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(find.text('2 items in your cart'), findsOneWidget);
      expect(_textOf(tester, 'cart-summary-items'), '\$49.98');
      expect(_textOf(tester, 'cart-summary-delivery'), 'FREE');
      expect(_textOf(tester, 'cart-summary-total'), '\$49.98');
      expect(
        find.byKey(const ValueKey<String>('cart-free-shipping-qualified')),
        findsOneWidget,
      );

      // Decreasing returns to a single unit and restores the delivery fee.
      await _tapVisible(tester, _textInKey('cart-decrease-$_teeId'));
      await _settleCatalog(tester);
      expect(_inCartAction('1'), findsOneWidget);
      expect(_textOf(tester, 'cart-summary-delivery'), '\$5.99');
      expect(_textOf(tester, 'cart-summary-total'), '\$30.98');

      // Delete empties the cart and offers an undo action.
      await _tapVisible(tester, _textInKey('cart-delete-$_teeId'));
      await _settleCatalog(tester);
      expect(find.text('Removed from cart'), findsOneWidget);
      expect(find.text('Your ShopZone cart is empty'), findsOneWidget);
      expect(_inCartAction('0'), findsNothing);
      expect(find.byType(CartItemTile), findsNothing);

      // Undo restores the deleted line.
      await tester.tap(find.text('Undo'));
      await _settleCatalog(tester);
      expect(find.byType(CartItemTile), findsOneWidget);
      expect(_inCartAction('1'), findsOneWidget);
      expect(_textOf(tester, 'cart-summary-items'), '\$24.99');

      // Restarting the app restores the persisted cart from storage.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
      router = routerOf(tester);
      expect(_inCartAction('1'), findsOneWidget);

      router.go(AppRoutes.cart);
      await _settleCatalog(tester);
      expect(find.text(_teeTitle), findsOneWidget);
      expect(_textOf(tester, 'cart-summary-items'), '\$24.99');
      expect(_textOf(tester, 'cart-summary-total'), '\$30.98');

      // Clear cart asks for confirmation, then empties cart and storage.
      await _tapVisible(tester, _textInKey('cart-clear'));
      await tester.pumpAndSettle();
      expect(find.text('Clear your cart?'), findsOneWidget);
      await tester.tap(_textInKey('cart-clear-cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(CartItemTile), findsOneWidget);

      await _tapVisible(tester, _textInKey('cart-clear'));
      await tester.pumpAndSettle();
      await tester.tap(_textInKey('cart-clear-confirm'));
      await _settleCatalog(tester);
      expect(find.text('Cart cleared'), findsOneWidget);
      expect(find.text('Your ShopZone cart is empty'), findsOneWidget);
      expect(_inCartAction('0'), findsNothing);
      expect(
        jsonDecode(preferences.getString(StorageKeys.cartItems)!),
        <Object?>[],
      );

      // The empty state leads back to shopping.
      await _tapVisible(
        tester,
        find.widgetWithText(ShopZoneButton, 'Start shopping'),
      );
      await _settleCatalog(tester);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.products,
      );
      expect(find.byType(ProductCard), findsWidgets);
      expect(tester.takeException(), isNull);
      await _flushSnackBars(tester);
    },
  );

  testWidgets(
    'save for later moves an item to the wishlist where it can be added to '
    'the cart or removed',
    (WidgetTester tester) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1280, 900));
      final router = routerOf(tester);

      // Put the tee in the cart, then open the cart.
      await _openSearch(tester, router, 'Loom');
      await _tapVisible(tester, _cardAddButton(_teeId));
      await _settleCatalog(tester);
      expect(_inCartAction('1'), findsOneWidget);

      router.go(AppRoutes.cart);
      await _settleCatalog(tester);
      expect(find.byType(CartItemTile), findsOneWidget);

      // Save for later moves the line onto the wishlist.
      await _tapVisible(tester, _textInKey('cart-save-$_teeId'));
      await _settleCatalog(tester);
      expect(find.text('Saved for later'), findsOneWidget);
      expect(find.text('Your ShopZone cart is empty'), findsOneWidget);
      expect(
        jsonDecode(preferences.getString(StorageKeys.wishlistItems)!),
        <Object?>[_teeId],
      );
      expect(
        jsonDecode(preferences.getString(StorageKeys.cartItems)!),
        <Object?>[],
      );

      // Follow the SnackBar action to the wishlist page.
      await tester.tap(find.text('View wishlist'));
      await _settleCatalog(tester);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.wishlist,
      );
      expect(find.text('Your Wishlist'), findsOneWidget);
      expect(find.text('1 product'), findsOneWidget);
      expect(find.text('1 saved product'), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.byKey(const ValueKey<String>(_teeId)), findsOneWidget);

      // Add every saved product to the cart.
      await _tapVisible(tester, _textInKey('wishlist-add-all'));
      await _settleCatalog(tester);
      expect(find.text('Added 1 item to cart'), findsOneWidget);
      expect(_inCartAction('1'), findsOneWidget);

      // Clearing the wishlist empties it but keeps the cart untouched.
      await _tapVisible(tester, _textInKey('wishlist-clear'));
      await tester.pumpAndSettle();
      expect(find.text('Clear your wishlist?'), findsOneWidget);
      await tester.tap(_textInKey('wishlist-clear-confirm'));
      await _settleCatalog(tester);
      expect(find.text('Wishlist cleared'), findsOneWidget);
      expect(find.text('Your wishlist is empty'), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
      expect(_inCartAction('1'), findsOneWidget);
      expect(
        jsonDecode(preferences.getString(StorageKeys.wishlistItems)!),
        <Object?>[],
      );

      // The empty wishlist sends shoppers to the catalog.
      await _tapVisible(
        tester,
        find.widgetWithText(ShopZoneButton, 'Browse products'),
      );
      await _settleCatalog(tester);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.products,
      );

      // Hearting a product card saves it, and the wishlist card can remove it.
      final Finder firstSave = find.byTooltip('Save to wishlist').first;
      await _tapVisible(tester, firstSave);
      await _settleCatalog(tester);
      expect(find.text('Saved to wishlist'), findsOneWidget);
      final List<Object?> savedWishlist = jsonDecode(
        preferences.getString(StorageKeys.wishlistItems)!,
      ) as List<Object?>;
      expect(savedWishlist, hasLength(1));
      final String savedId = savedWishlist.single! as String;

      router.go(AppRoutes.wishlist);
      await _settleCatalog(tester);
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.byKey(ValueKey<String>(savedId)), findsOneWidget);

      await _tapVisible(tester, find.byTooltip('Remove from wishlist'));
      await _settleCatalog(tester);
      expect(find.text('Removed from wishlist'), findsOneWidget);
      expect(find.text('Your wishlist is empty'), findsOneWidget);
      expect(
        jsonDecode(preferences.getString(StorageKeys.wishlistItems)!),
        <Object?>[],
      );
      expect(tester.takeException(), isNull);
      await _flushSnackBars(tester);
    },
  );

  testWidgets('mobile cart and wishlist layouts fit small screens', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(390, 844));
    final router = routerOf(tester);

    // Empty wishlist on a phone.
    router.go(AppRoutes.wishlist);
    await _settleCatalog(tester);
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.widgetWithText(ShopZoneButton, 'Browse products'),
    );
    await _settleCatalog(tester);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.products);

    // Add the tee from search results on a phone.
    await _openSearch(tester, router, 'Loom');
    await _tapVisible(tester, _cardAddButton(_teeId));
    await _settleCatalog(tester);
    expect(_inCartAction('1'), findsOneWidget);
    expect(tester.takeException(), isNull);

    router.go(AppRoutes.cart);
    await _settleCatalog(tester);
    expect(find.byType(CartItemTile), findsOneWidget);
    expect(find.text(_teeTitle), findsOneWidget);
    expect(_textOf(tester, 'cart-summary-total'), '\$30.98');
    expect(tester.takeException(), isNull);

    // The quantity stepper works on the compact layout too.
    await _tapVisible(tester, _textInKey('cart-increase-$_teeId'));
    await _settleCatalog(tester);
    expect(_inCartAction('2'), findsOneWidget);
    expect(_textOf(tester, 'cart-summary-total'), '\$49.98');
    expect(tester.takeException(), isNull);

    // Proceeding to checkout opens the checkout preview route for now.
    await _tapVisible(tester, _textInKey('cart-checkout'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.checkout);
    expect(find.text('SECTION PREVIEW · PHASE 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _flushSnackBars(tester);
  });

  testWidgets('stored cart and wishlist are restored and skip missing items', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences(
      <String, Object>{
        StorageKeys.cartItems: jsonEncode(<Map<String, Object>>[
          <String, Object>{'productId': _teeId, 'quantity': 2},
          <String, Object>{'productId': 'missing-product', 'quantity': 1},
        ]),
        StorageKeys.wishlistItems: jsonEncode(<String>[
          _headphonesId,
          'missing-product',
          _teeId,
        ]),
      },
    );
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    // Stale lines are dropped once the catalog resolves, so the badge, storage
    // and cart page all agree on what is actually in the cart.
    router.go(AppRoutes.cart);
    await _settleCatalog(tester);
    expect(_inCartAction('2'), findsOneWidget);
    expect(find.byType(CartItemTile), findsOneWidget);
    expect(find.text(_teeTitle), findsOneWidget);
    expect(_textOf(tester, 'cart-summary-items'), '\$49.98');
    expect(_textOf(tester, 'cart-summary-delivery'), 'FREE');
    expect(_textOf(tester, 'cart-summary-total'), '\$49.98');
    expect(jsonDecode(preferences.getString(StorageKeys.cartItems)!), <Object?>[
      <String, Object?>{'productId': _teeId, 'quantity': 2},
    ]);

    // Saved ids that no longer exist are skipped and pruned the same way.
    router.go(AppRoutes.wishlist);
    await _settleCatalog(tester);
    expect(find.byType(ProductCard), findsNWidgets(2));
    expect(find.text('2 products'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>(_headphonesId)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>(_teeId)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('missing-product')), findsNothing);
    expect(
      jsonDecode(preferences.getString(StorageKeys.wishlistItems)!),
      <Object?>[_headphonesId, _teeId],
    );
    expect(tester.takeException(), isNull);
  });
}
