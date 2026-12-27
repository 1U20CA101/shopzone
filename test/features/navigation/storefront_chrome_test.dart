import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/core/constants/storage_keys.dart';
import 'package:shopzone/features/cart/presentation/providers/cart_providers.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_card.dart';
import 'package:shopzone/features/navigation/presentation/widgets/category_drawer.dart';
import 'package:shopzone/features/navigation/presentation/widgets/cart_action.dart';
import 'package:shopzone/features/navigation/presentation/widgets/footer_sections.dart';
import 'package:shopzone/features/navigation/presentation/widgets/secondary_nav_bar.dart';
import 'package:shopzone/features/navigation/presentation/widgets/storefront_footer.dart';
import 'package:shopzone/features/navigation/presentation/widgets/storefront_header.dart';

import '../../helpers/test_app.dart';

Finder _inHeader(Finder matching) {
  return find.descendant(of: find.byType(StorefrontHeader), matching: matching);
}

Finder _inSecondaryNav(Finder matching) {
  return find.descendant(of: find.byType(SecondaryNavBar), matching: matching);
}

Finder _inDrawer(Finder matching) {
  return find.descendant(of: find.byType(CategoryDrawer), matching: matching);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('StorefrontHeader', () {
    testWidgets(
      'desktop shows delivery, full search, account, orders and cart',
      (WidgetTester tester) async {
        final SharedPreferences preferences = await createTestPreferences();
        await pumpShopZone(
          tester,
          preferences,
          viewport: const Size(1440, 900),
        );

        expect(_inHeader(find.text('Deliver to')), findsOneWidget);
        expect(_inHeader(find.text('New York 10001')), findsOneWidget);
        expect(_inHeader(find.text('Hello, sign in')), findsOneWidget);
        expect(_inHeader(find.text('Account & Lists')), findsOneWidget);
        expect(_inHeader(find.text('Returns')), findsOneWidget);
        expect(_inHeader(find.text('& Orders')), findsOneWidget);
        expect(_inHeader(find.text('Cart')), findsOneWidget);
        expect(
          _inHeader(find.byKey(const Key('nav-search-field'))),
          findsOneWidget,
        );
        expect(_inHeader(find.byTooltip('Search')), findsOneWidget);
        expect(_inHeader(find.byTooltip('Open menu')), findsNothing);
        expect(
          _inHeader(find.text('Free delivery on orders over \$35')),
          findsOneWidget,
        );

        // Secondary nav quick links.
        expect(_inSecondaryNav(find.text('All')), findsOneWidget);
        expect(_inSecondaryNav(find.text('Deals')), findsOneWidget);
        expect(_inSecondaryNav(find.text('Best Sellers')), findsOneWidget);
        expect(_inSecondaryNav(find.text('New Arrivals')), findsOneWidget);
        expect(_inSecondaryNav(find.text('Wishlist')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('header actions navigate and stay usable on every page', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
      final router = routerOf(tester);

      await tester.tap(_inHeader(find.text('& Orders')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.orders);
      expect(find.text('SECTION PREVIEW · PHASE 7'), findsOneWidget);

      await tester.tap(_inHeader(find.text('Account & Lists')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(find.text('SECTION PREVIEW · PHASE 6'), findsOneWidget);

      await tester.tap(_inHeader(find.text('Cart')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.cart);
      expect(find.text('Shopping Cart'), findsOneWidget);
      expect(find.text('Your ShopZone cart is empty'), findsOneWidget);

      // The logo returns to the storefront home.
      await tester.tap(_inHeader(find.byTooltip('ShopZone home')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.text('Shop by department'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet keeps two rows and reveals actions progressively', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(820, 1180));

      expect(_inHeader(find.byTooltip('Open menu')), findsOneWidget);
      expect(_inHeader(find.text('Deliver to')), findsOneWidget);
      expect(_inHeader(find.text('Account & Lists')), findsOneWidget);
      expect(_inHeader(find.text('& Orders')), findsOneWidget);
      expect(_inHeader(find.text('Cart')), findsOneWidget);
      // Promo only appears on laptop/desktop.
      expect(
        _inHeader(find.text('Free delivery on orders over \$35')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);

      // A narrower tablet hides the delivery and orders shortcuts and keeps
      // the search field on its own row.
      await pumpShopZone(tester, preferences, viewport: const Size(640, 960));
      expect(_inHeader(find.byTooltip('Open menu')), findsOneWidget);
      expect(_inHeader(find.text('Deliver to')), findsNothing);
      expect(_inHeader(find.text('Account & Lists')), findsNothing);
      expect(_inHeader(find.byTooltip('Account and lists')), findsOneWidget);
      expect(_inHeader(find.text('& Orders')), findsNothing);
      expect(_inHeader(find.text('Cart')), findsOneWidget);
      expect(
        _inHeader(find.byKey(const Key('nav-search-field'))),
        findsOneWidget,
      );
      // A 1024-wide laptop stays on the two-row layout so the search field
      // keeps a comfortable width.
      await pumpShopZone(tester, preferences, viewport: const Size(1024, 768));
      expect(_inHeader(find.byTooltip('Open menu')), findsOneWidget);
      expect(_inHeader(find.text('Deliver to')), findsOneWidget);
      expect(_inHeader(find.text('Account & Lists')), findsOneWidget);
      expect(_inHeader(find.text('& Orders')), findsOneWidget);
      expect(
        _inHeader(find.text('Search ShopZone for products, brands and more')),
        findsOneWidget,
      );
      // The delivery promo still appears from the laptop breakpoint up.
      expect(
        _inHeader(find.text('Free delivery on orders over \$35')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile shows icon actions and a compact search field', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(390, 844));

      expect(_inHeader(find.byTooltip('Open menu')), findsOneWidget);
      expect(_inHeader(find.byTooltip('Account and lists')), findsOneWidget);
      expect(_inHeader(find.text('Hello, sign in')), findsNothing);
      expect(_inHeader(find.text('Cart')), findsNothing);
      expect(_inHeader(find.text('Deliver to')), findsNothing);
      expect(
        _inHeader(find.byKey(const Key('nav-search-field'))),
        findsOneWidget,
      );
      expect(_inHeader(find.text('Search ShopZone')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CartAction', () {
    Finder badge(String text) {
      return find.descendant(
        of: find.byType(CartAction),
        matching: find.text(text),
      );
    }

    testWidgets('hides the badge when the cart is empty', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

      expect(badge('0'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the live count and caps large carts at 99+', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(
        tester,
        preferences,
        viewport: const Size(1280, 800),
        overrides: [cartItemCountProvider.overrideWithValue(3)],
      );
      expect(badge('3'), findsOneWidget);

      await pumpShopZone(
        tester,
        preferences,
        viewport: const Size(1280, 800),
        overrides: [cartItemCountProvider.overrideWithValue(120)],
      );
      expect(badge('99+'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CategoryDrawer', () {
    testWidgets('mobile menu opens the department drawer and navigates', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(390, 844));
      final router = routerOf(tester);

      await tester.tap(_inHeader(find.byTooltip('Open menu')));
      await tester.pumpAndSettle();

      expect(_inDrawer(find.text('Shop by department')), findsOneWidget);
      expect(_inDrawer(find.text('Help & settings')), findsOneWidget);
      expect(_inDrawer(find.text('Deliver to')), findsOneWidget);
      expect(_inDrawer(find.text('New York 10001')), findsOneWidget);
      expect(_inDrawer(find.byTooltip('Close menu')), findsOneWidget);
      expect(_inDrawer(find.text('Customer Service')), findsOneWidget);

      await tester.tap(_inDrawer(find.text('Home & Kitchen')));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/category/home-kitchen',
      );
      expect(
        find.textContaining('Shop Home & Kitchen at ShopZone'),
        findsOneWidget,
      );
      expect(find.byType(ProductCard), findsWidgets);
      // The drawer closes after navigating; the department is mirrored in
      // the search bar's department picker.
      expect(_inDrawer(find.text('Shop by department')), findsNothing);
      expect(_inHeader(find.text('Home & Kitchen')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'changing the location from the drawer updates the storefront',
      (WidgetTester tester) async {
        final SharedPreferences preferences = await createTestPreferences();
        await pumpShopZone(tester, preferences, viewport: const Size(390, 844));

        await tester.tap(_inHeader(find.byTooltip('Open menu')));
        await tester.pumpAndSettle();
        expect(_inDrawer(find.text('New York 10001')), findsOneWidget);

        await tester.tap(_inDrawer(find.text('Deliver to')));
        await tester.pumpAndSettle();
        expect(_inDrawer(find.text('Shop by department')), findsNothing);
        expect(find.text('Choose your location'), findsOneWidget);

        await tester.tap(find.text('Chicago, IL'));
        await tester.pumpAndSettle();
        expect(find.text('Choose your location'), findsNothing);
        expect(find.text('Delivering to Chicago 60601'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the secondary "All" button opens the drawer and the close '
        'button dismisses it', (WidgetTester tester) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1024, 768));

      await tester.tap(_inSecondaryNav(find.text('All')));
      await tester.pumpAndSettle();
      expect(_inDrawer(find.text('Shop by department')), findsOneWidget);

      await tester.tap(_inDrawer(find.byTooltip('Close menu')));
      await tester.pumpAndSettle();
      expect(_inDrawer(find.text('Shop by department')), findsNothing);

      // Account shortcut inside the drawer navigates to sign in.
      await tester.tap(_inSecondaryNav(find.text('All')));
      await tester.pumpAndSettle();
      await tester.tap(_inDrawer(find.text('Account & Lists')));
      await tester.pumpAndSettle();
      expect(
        routerOf(tester).routeInformationProvider.value.uri.path,
        AppRoutes.login,
      );
      expect(find.text('SECTION PREVIEW · PHASE 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Delivery location', () {
    testWidgets('picking a location updates header, footer and storage', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));

      await tester.tap(_inHeader(find.text('New York 10001')));
      await tester.pumpAndSettle();
      expect(find.text('Choose your location'), findsOneWidget);
      expect(find.text('Austin, TX'), findsOneWidget);

      await tester.tap(find.text('Austin, TX'));
      await tester.pumpAndSettle();

      expect(find.text('Choose your location'), findsNothing);
      expect(_inHeader(find.text('Austin 78701')), findsOneWidget);
      expect(_inHeader(find.text('New York 10001')), findsNothing);
      expect(find.text('Delivering to Austin 78701'), findsOneWidget);

      final Map<String, Object?> stored = jsonDecode(
        preferences.getString(StorageKeys.deliveryLocation)!,
      ) as Map<String, Object?>;
      expect(stored['city'], 'Austin');
      expect(stored['region'], 'TX');
      expect(stored['postalCode'], '78701');

      // Cancelling keeps the current location.
      await tester.tap(_inHeader(find.text('Austin 78701')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seattle, WA'));
      await tester.pumpAndSettle();
      expect(_inHeader(find.text('Seattle 98101')), findsOneWidget);

      // Closing with the X or Cancel leaves the location untouched.
      await tester.tap(_inHeader(find.text('Seattle 98101')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(_inHeader(find.text('Seattle 98101')), findsOneWidget);

      await tester.tap(_inHeader(find.text('Seattle 98101')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(_inHeader(find.text('Seattle 98101')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a stored location is restored on the next launch', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences({
        StorageKeys.deliveryLocation: jsonEncode(<String, String>{
          'city': 'Chicago',
          'region': 'IL',
          'postalCode': '60601',
        }),
      });
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));

      expect(_inHeader(find.text('Chicago 60601')), findsOneWidget);
      expect(find.text('Delivering to Chicago 60601'), findsOneWidget);
    });
  });

  group('SecondaryNavBar', () {
    testWidgets('links navigate, highlight the active link and return home', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
      final router = routerOf(tester);

      await tester.tap(_inSecondaryNav(find.text('New Arrivals')));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.newArrivals,
      );
      expect(find.text('JUST LANDED'), findsOneWidget);
      expect(find.byType(ProductCard), findsWidgets);

      final Text active = tester.widget<Text>(
        _inSecondaryNav(find.text('New Arrivals')),
      );
      final Text inactive = tester.widget<Text>(
        _inSecondaryNav(find.text('Deals')),
      );
      expect(active.style?.fontWeight, FontWeight.w700);
      expect(inactive.style?.fontWeight, FontWeight.w500);

      await tester.ensureVisible(_inHeader(find.byTooltip('ShopZone home')));
      await tester.pumpAndSettle();
      await tester.tap(_inHeader(find.byTooltip('ShopZone home')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.text('Shop by department'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('StorefrontFooter', () {
    testWidgets('desktop footer links navigate and Back to top scrolls home', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));
      final router = routerOf(tester);

      expect(pageScrollOffset(tester), 0);
      await scrollPageToBottom(tester);
      expect(pageScrollOffset(tester), greaterThan(300));

      expect(find.byType(FooterAccordionSection), findsNothing);
      expect(find.byType(FooterLinkColumn), findsNWidgets(3));

      final Finder backToTop = find.text('Back to top');
      expect(backToTop.hitTestable(), findsOneWidget);
      await tester.tap(backToTop);
      await tester.pumpAndSettle();
      expect(pageScrollOffset(tester), 0);

      await scrollPageToBottom(tester);
      final Finder privacyLinks = find.descendant(
        of: find.byType(StorefrontFooter),
        matching: find.text('Privacy Policy'),
      );
      // One link in the Help & Support column, one in the legal bar.
      expect(privacyLinks, findsNWidgets(2));
      await tester.ensureVisible(privacyLinks.first);
      await tester.pumpAndSettle();
      await tester.tap(privacyLinks.first);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.privacyPolicy,
      );
      expect(find.text('SECTION PREVIEW · PHASE 8'), findsOneWidget);
      expect(
        find.textContaining('The full privacy policy is being prepared'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile footer collapses link groups into accordions', (
      WidgetTester tester,
    ) async {
      final SharedPreferences preferences = await createTestPreferences();
      await pumpShopZone(tester, preferences, viewport: const Size(390, 844));
      final router = routerOf(tester);

      await scrollPageToBottom(tester);
      expect(find.byType(FooterLinkColumn), findsNothing);
      expect(find.byType(FooterAccordionSection), findsNWidgets(3));
      expect(
        find.text('© 2026 ShopZone Commerce. All rights reserved.'),
        findsOneWidget,
      );

      AnimatedCrossFade accordionOf(String title) {
        final Finder section = find.ancestor(
          of: find.text(title),
          matching: find.byType(FooterAccordionSection),
        );
        return tester.widget<AnimatedCrossFade>(
          find.descendant(
            of: section,
            matching: find.byType(AnimatedCrossFade),
          ),
        );
      }

      // Collapsed by default and not tappable.
      expect(accordionOf('Shop').crossFadeState, CrossFadeState.showFirst);
      expect(
        accordionOf('Your Account').crossFadeState,
        CrossFadeState.showFirst,
      );
      expect(find.text('All Categories').hitTestable(), findsNothing);

      final Finder shopHeading = find.text('Shop');
      await tester.ensureVisible(shopHeading);
      await tester.pumpAndSettle();
      await tester.tap(shopHeading);
      await tester.pumpAndSettle();

      expect(accordionOf('Shop').crossFadeState, CrossFadeState.showSecond);
      expect(
        accordionOf('Your Account').crossFadeState,
        CrossFadeState.showFirst,
      );

      final Finder allCategories = find.text('All Categories');
      await tester.ensureVisible(allCategories);
      await tester.pumpAndSettle();
      await tester.tap(allCategories);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.categories,
      );
      expect(find.text('SHOP BY DEPARTMENT'), findsOneWidget);
      expect(find.text('All Categories'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
