import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/core/widgets/shopzone_button.dart';
import 'package:shopzone/features/catalog/presentation/widgets/category_tile.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_card.dart';
import 'package:shopzone/features/navigation/presentation/widgets/cart_action.dart';

import 'helpers/test_app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('home renders the hero, departments and product sections', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));

    // Hero carousel with a working primary promotion.
    expect(find.text('Savings that land\nat your door.'), findsOneWidget);
    expect(find.text('SHOPZONE DEAL DAYS'), findsOneWidget);

    // Departments and merchandising sections backed by the catalog.
    expect(find.text('Shop by department'), findsOneWidget);
    expect(find.byType(CategoryTile), findsNWidgets(10));
    expect(find.text("Today's Deals"), findsOneWidget);
    expect(find.text('Best Sellers'), findsWidgets);
    expect(find.text('New Arrivals'), findsWidgets);
    expect(find.byType(ProductCard), findsNWidgets(25));
    expect(find.text('DEAL OF THE DAY'), findsOneWidget);

    // The real storefront chrome wraps the page.
    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text('New York 10001'), findsOneWidget);
    expect(find.text('Account & Lists'), findsOneWidget);
    expect(find.text('Back to top'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home fits a mobile viewport and scrolls to the footer', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(390, 844));

    expect(find.text('Savings that land\nat your door.'), findsOneWidget);
    expect(find.text('Shop by department'), findsOneWidget);
    expect(pageScrollOffset(tester), 0);
    expect(tester.takeException(), isNull);

    await tester.dragFrom(const Offset(195, 560), const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(pageScrollOffset(tester), greaterThan(100));

    await scrollPageToBottom(tester);
    expect(find.text('Back to top'), findsOneWidget);
    expect(
      find.text('© 2026 ShopZone Commerce. All rights reserved.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('product cards add to cart and save to the wishlist', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));

    final Finder saveButton = find.byTooltip('Save to wishlist').first;
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Saved to wishlist'), findsOneWidget);
    expect(find.byTooltip('Remove from wishlist'), findsWidgets);

    final Finder addButton = find
        .widgetWithText(ShopZoneButton, 'Add to cart')
        .first;
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Added to cart'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(CartAction), matching: find.text('1')),
      findsOneWidget,
    );

    // Let the SnackBar timeout elapse so no timers remain at teardown.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown routes show the branded 404 page and recover', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));
    final router = routerOf(tester);

    router.go('/missing-page');
    await tester.pumpAndSettle();

    expect(find.text('ERROR 404'), findsOneWidget);
    expect(find.text('We could not find that page.'), findsOneWidget);
    expect(find.text('Requested path: /missing-page'), findsOneWidget);

    await tester.tap(find.text('Back to ShopZone'));
    await tester.pumpAndSettle();

    expect(find.text('Shop by department'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps router state in sync across 404 and recovery', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final router = routerOf(tester);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);

    router.go('/missing-page');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/missing-page');

    await tester.tap(find.text('Back to ShopZone'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
  });
}
