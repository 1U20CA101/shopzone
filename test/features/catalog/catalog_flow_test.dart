import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/core/constants/storage_keys.dart';
import 'package:shopzone/core/widgets/shopzone_button.dart';
import 'package:shopzone/features/catalog/presentation/widgets/category_tile.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_card.dart';
import 'package:shopzone/features/home/presentation/widgets/hero_carousel.dart';
import 'package:shopzone/features/navigation/presentation/widgets/cart_action.dart';
import 'package:shopzone/features/navigation/presentation/widgets/storefront_header.dart';

import '../../helpers/test_app.dart';

const String _headphonesId = 'sonicwave-h700-headphones';
const String _headphonesTitle =
    'SonicWave H700 Active Noise Cancelling Wireless Headphones';

Finder _inHeader(Finder matching) {
  return find.descendant(of: find.byType(StorefrontHeader), matching: matching);
}

/// The directory page eyebrow. Unlike its title ("All Categories"), this text
/// only exists on the directory page and not in the storefront footer.
final Finder _allCategoriesHeading = find.text('SHOP BY DEPARTMENT');

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('hero CTA opens deals and department tiles open listings', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    // Hero primary CTA leads to the real deals listing.
    final Finder heroCta = find.descendant(
      of: find.byType(HeroCarousel),
      matching: find.text("Shop today's deals"),
    );
    expect(heroCta, findsOneWidget);
    await tester.tap(heroCta);
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.deals);
    expect(find.text('DEAL DAYS'), findsOneWidget);
    expect(
      find.textContaining('Limited-time prices on shopper favourites'),
      findsOneWidget,
    );
    expect(find.byType(ProductCard), findsWidgets);

    // Return home and open a department tile.
    await tester.tap(_inHeader(find.byTooltip('ShopZone home')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);

    final Finder electronicsTile = find.widgetWithText(
      CategoryTile,
      'Electronics',
    );
    await tester.ensureVisible(electronicsTile);
    await tester.pumpAndSettle();
    await tester.tap(electronicsTile);
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.category('electronics'),
    );
    expect(find.textContaining('Shop Electronics at ShopZone'), findsOneWidget);
    expect(find.text('6 products'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(6));

    // The department is mirrored in the header search bar picker.
    expect(_inHeader(find.text('Electronics')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The categories directory lists every department with a real entry.
    router.go(AppRoutes.categories);
    await tester.pumpAndSettle();
    expect(_allCategoriesHeading, findsOneWidget);
    expect(find.byType(CategoryShowcaseCard), findsNWidgets(10));
    expect(tester.takeException(), isNull);
  });

  testWidgets('all products listing pages through the catalog', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.products);
    await tester.pumpAndSettle();

    expect(find.text('Shop everything'.toUpperCase()), findsOneWidget);
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(20));

    final Finder showMore = find.widgetWithText(
      ShopZoneButton,
      'Show more products',
    );
    await tester.ensureVisible(showMore);
    await tester.pumpAndSettle();
    await tester.tap(showMore);
    await tester.pumpAndSettle();

    expect(find.text('Showing 40 of 60 products'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(40));

    await tester.ensureVisible(showMore);
    await tester.pumpAndSettle();
    await tester.tap(showMore);
    await tester.pumpAndSettle();

    expect(find.text('Showing 60 of 60 products'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(60));
    expect(
      find.widgetWithText(ShopZoneButton, 'Show more products'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('product details offers gallery, cart and wishlist actions', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.productDetails(_headphonesId));
    await tester.pumpAndSettle();

    // Core product information.
    expect(find.text(_headphonesTitle), findsOneWidget);
    expect(find.text('\$149.99'), findsOneWidget);
    expect(find.text('\$229.99'), findsOneWidget);
    expect(find.text('You save \$80.00'), findsOneWidget);
    expect(find.text('About this item'), findsOneWidget);
    expect(find.text('Product specifications'), findsOneWidget);
    expect(find.text('Customer reviews'), findsOneWidget);
    expect(
      find.text('Adaptive hybrid ANC blocks up to 95% of ambient noise.'),
      findsOneWidget,
    );

    // Gallery thumbnails switch the main image.
    expect(find.byTooltip('View image 1 of 3'), findsOneWidget);
    final Finder secondThumb = find.byTooltip('View image 2 of 3');
    await tester.ensureVisible(secondThumb);
    await tester.pumpAndSettle();
    await tester.tap(secondThumb);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('gallery-$_headphonesId-1')),
      findsOneWidget,
    );

    // Quantity selector feeds both cart actions.
    final Finder increaseQuantity = find.byTooltip('Increase quantity');
    await tester.ensureVisible(increaseQuantity);
    await tester.pumpAndSettle();
    await tester.tap(increaseQuantity);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Wishlist toggle.
    final Finder addToList = find.widgetWithText(ShopZoneButton, 'Add to list');
    await tester.ensureVisible(addToList);
    await tester.pumpAndSettle();
    await tester.tap(addToList);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.widgetWithText(ShopZoneButton, 'Saved to wishlist'),
      findsOneWidget,
    );

    // Add two units to the cart.
    final Finder addToCart = find.widgetWithIcon(
      ShopZoneButton,
      Icons.add_shopping_cart_rounded,
    );
    await tester.ensureVisible(addToCart);
    await tester.pumpAndSettle();
    await tester.tap(addToCart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Added to cart'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(CartAction), matching: find.text('2')),
      findsOneWidget,
    );

    final List<Object?>? storedCart = jsonDecode(
      preferences.getString(StorageKeys.cartItems)!,
    ) as List<Object?>?;
    expect(storedCart, hasLength(1));
    expect(
      (storedCart!.first as Map<String, Object?>)['productId'],
      _headphonesId,
    );
    expect((storedCart.first as Map<String, Object?>)['quantity'], 2);

    // Buy now adds to the cart and opens it.
    final Finder buyNow = find.widgetWithText(ShopZoneButton, 'Buy now');
    await tester.ensureVisible(buyNow);
    await tester.pumpAndSettle();
    await tester.tap(buyNow);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.cart);

    // The visited product is remembered on the home page.
    await tester.tap(_inHeader(find.byTooltip('ShopZone home')));
    await tester.pumpAndSettle();
    expect(find.text('Recently viewed'), findsOneWidget);
    expect(find.text(_headphonesTitle), findsWidgets);

    final List<Object?>? storedRecent = jsonDecode(
      preferences.getString(StorageKeys.recentlyViewed)!,
    ) as List<Object?>?;
    expect(storedRecent, <String>[_headphonesId]);

    // Let the SnackBar timeout elapse so no timers remain at teardown.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown products and departments explain and recover', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.productDetails('does-not-exist'));
    await tester.pumpAndSettle();
    expect(find.text('Product not available'), findsOneWidget);
    expect(find.text('We could not find that product.'), findsOneWidget);

    await tester.tap(find.text('Continue shopping'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    expect(find.text('Shop by department'), findsOneWidget);

    router.go(AppRoutes.category('not-a-department'));
    await tester.pumpAndSettle();
    expect(find.text('Department not found'), findsOneWidget);
    expect(
      find.textContaining('We could not find a department called'),
      findsOneWidget,
    );

    await tester.tap(find.text('Browse departments'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.categories,
    );
    expect(_allCategoriesHeading, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
