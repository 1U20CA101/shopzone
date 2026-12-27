import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/features/catalog/domain/models/product.dart';
import 'package:shopzone/features/catalog/domain/models/product_query.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_card.dart';

import '../../helpers/test_app.dart';

/// Products currently rendered in the results grid, in visual order.
List<Product> _displayedProducts(WidgetTester tester) {
  return tester
      .widgetList<ProductCard>(find.byType(ProductCard))
      .map((ProductCard card) => card.product)
      .toList(growable: false);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _selectSort(WidgetTester tester, String label) async {
  final Finder sort = find.byKey(const ValueKey<String>('catalog-sort'));
  await tester.ensureVisible(sort);
  await tester.pumpAndSettle();
  await tester.tap(sort);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('category listings filter by brand, price and stock', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.category('electronics'));
    await tester.pumpAndSettle();
    expect(find.text('6 products'), findsOneWidget);
    expect(find.text('Showing 6 of 6 products'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(6));

    // Narrow to one brand.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-brand-Vertex')),
    );
    expect(find.text('2 products'), findsOneWidget);
    expect(find.text('Showing 2 of 2 products'), findsOneWidget);
    final List<Product> vertexProducts = _displayedProducts(tester);
    expect(vertexProducts, hasLength(2));
    expect(
      vertexProducts.every((Product product) => product.brand == 'Vertex'),
      isTrue,
    );
    expect(find.text('Brand: Vertex'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(const ValueKey<String>('filter-brand-Vertex')),
          )
          .selected,
      isTrue,
    );

    // Combine the brand with a price bracket: only the action camera fits.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-price-\$100 to \$200')),
    );
    expect(find.text('Showing 1 product'), findsOneWidget);
    final List<Product> narrowed = _displayedProducts(tester);
    expect(narrowed, hasLength(1));
    expect(narrowed.single.id, 'vertex-action-cam-5k');
    expect(find.text('Price: \$100 to \$200'), findsOneWidget);

    // Removing one active chip keeps the other filter.
    await tester.tap(find.byTooltip('Remove Brand: Vertex'));
    await tester.pumpAndSettle();
    expect(find.text('Brand: Vertex'), findsNothing);
    expect(find.text('Price: \$100 to \$200'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(2));

    // Removing the remaining chip restores the full department.
    await tester.tap(find.byTooltip('Remove Price: \$100 to \$200'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 6 of 6 products'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(6));

    // In stock hides the out-of-stock action camera.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-in-stock')),
    );
    expect(find.text('5 products'), findsOneWidget);
    expect(find.text('Showing 5 of 5 products'), findsOneWidget);
    final List<Product> inStock = _displayedProducts(tester);
    expect(inStock, hasLength(5));
    expect(inStock.every((Product product) => product.inStock), isTrue);
    expect(find.byTooltip('Remove In stock'), findsOneWidget);

    // Clear all resets the filters from the active chip row.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('active-filters-clear')),
    );
    expect(find.text('Showing 6 of 6 products'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(const ValueKey<String>('filter-in-stock')),
          )
          .selected,
      isFalse,
    );
    expect(find.text('5 products'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('brand, price and rating combinations can yield an empty state', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.category('electronics'));
    await tester.pumpAndSettle();

    // Vertex products are both above $100, so pairing with "Under $25" is
    // empty and should explain how to recover.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-brand-Vertex')),
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-price-Under \$25')),
    );
    expect(find.byType(ProductCard), findsNothing);
    expect(
      find.text(
        'No products match the selected filters. Clear them to see '
        'everything in this collection again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Nothing in Electronics yet'), findsOneWidget);

    await _tapVisible(tester, find.text('Clear filters'));
    expect(find.text('Showing 6 of 6 products'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(6));

    // A rating floor alone is remembered as an active filter chip.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-rating-4')),
    );
    expect(find.byTooltip('Remove 4 stars & up'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(6));
    expect(
      _displayedProducts(tester)
          .every((Product product) => product.rating >= 4),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('all products sorts results and filters by department', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.products);
    await tester.pumpAndSettle();
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);
    expect(_displayedProducts(tester), hasLength(20));

    await _selectSort(tester, 'Price: Low to High');
    final List<Product> cheapestFirst = _displayedProducts(tester);
    expect(cheapestFirst, hasLength(20));
    expect(cheapestFirst.first.price, 12.99);
    for (int i = 1; i < cheapestFirst.length; i++) {
      expect(
        cheapestFirst[i].price >= cheapestFirst[i - 1].price,
        isTrue,
        reason: 'Prices should ascend at position $i',
      );
    }
    expect(
      tester
          .widget<DropdownButton<ProductSort>>(
            find.byKey(const ValueKey<String>('catalog-sort')),
          )
          .value,
      ProductSort.priceLowToHigh,
    );

    await _selectSort(tester, 'Avg. Customer Review');
    final List<Product> topRated = _displayedProducts(tester);
    for (int i = 1; i < topRated.length; i++) {
      expect(
        topRated[i].rating <= topRated[i - 1].rating,
        isTrue,
        reason: 'Ratings should descend at position $i',
      );
    }

    // Scope the ranked list to Electronics through the department filter.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-department-electronics')),
    );
    expect(find.text('6 products'), findsOneWidget);
    expect(find.text('Showing 6 of 6 products'), findsOneWidget);
    final List<Product> electronics = _displayedProducts(tester);
    expect(electronics, hasLength(6));
    expect(
      electronics.every(
        (Product product) => product.categoryId == 'electronics',
      ),
      isTrue,
    );
    expect(find.text('Department: Electronics'), findsOneWidget);

    // Clearing all filters also resets the scope and sort order.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('active-filters-clear')),
    );
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);
    expect(find.text('Department: Electronics'), findsNothing);
    expect(
      tester
          .widget<DropdownButton<ProductSort>>(
            find.byKey(const ValueKey<String>('catalog-sort')),
          )
          .value,
      ProductSort.featured,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('search results combine query, filters and sorting', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 900));

    final Finder field = find.byKey(const Key('nav-search-field'));
    await tester.enterText(field, 'wireless');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final Uri uri = routerOf(tester).routeInformationProvider.value.uri;
    expect(uri.path, AppRoutes.search);
    expect(uri.queryParameters['q'], 'wireless');
    expect(find.text('Results for “wireless”'), findsOneWidget);
    expect(find.text('SEARCH RESULTS'), findsOneWidget);
    expect(find.text('RECENT SEARCHES'), findsNothing);
    expect(find.byType(InputChip), findsOneWidget);
    expect(find.byType(ProductCard), findsWidgets);
    final int allWireless = _displayedProducts(tester).length;
    expect(allWireless, greaterThan(2));

    // Brand facet narrows the search results.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-brand-SonicWave')),
    );
    final List<Product> sonicWave = _displayedProducts(tester);
    expect(sonicWave, hasLength(2));
    expect(find.text('Showing 2 of 2 products'), findsOneWidget);
    expect(
      sonicWave.every((Product product) => product.brand == 'SonicWave'),
      isTrue,
    );
    expect(find.text('Brand: SonicWave'), findsOneWidget);
    // Recent search chips are untouched by catalog filters.
    expect(find.byType(InputChip), findsOneWidget);

    // Adding a price bracket leaves the over-ear headphones only.
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('filter-price-\$50 to \$100')),
    );
    expect(find.text('Showing 1 product'), findsOneWidget);
    expect(_displayedProducts(tester).single.id, 'sonicwave-buds-air-2');

    // Sorting then removing the price filter keeps the remaining brand filter.
    await _selectSort(tester, 'Price: High to Low');
    await tester.tap(find.byTooltip('Remove Price: \$50 to \$100'));
    await tester.pumpAndSettle();
    final List<Product> sorted = _displayedProducts(tester);
    expect(sorted, hasLength(2));
    expect(sorted.first.id, 'sonicwave-h700-headphones');
    expect(sorted.first.price, greaterThan(sorted.last.price));
    expect(find.text('Brand: SonicWave'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('active-filters-clear')),
    );
    expect(find.text('Brand: SonicWave'), findsNothing);
    expect(_displayedProducts(tester).length, allWireless);
    expect(
      tester
          .widget<DropdownButton<ProductSort>>(
            find.byKey(const ValueKey<String>('catalog-sort')),
          )
          .value,
      ProductSort.featured,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search with no matches explains and offers a way forward', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 900));
    final router = routerOf(tester);

    router.go(AppRoutes.searchResults(query: 'zzzz not a product'));
    await tester.pumpAndSettle();

    expect(find.text('Results for “zzzz not a product”'), findsOneWidget);
    expect(find.text('No results for “zzzz not a product”'), findsOneWidget);
    expect(find.byType(ProductCard), findsNothing);

    final Finder browseAll = find.text('Browse all products');
    await _tapVisible(tester, browseAll);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.products);
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile filter sheet applies, resets and closes', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(390, 844));
    final router = routerOf(tester);

    router.go(AppRoutes.products);
    await tester.pumpAndSettle();
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);

    // No desktop sidebar on mobile: the Filters button opens a bottom sheet.
    final Finder filtersButton = find.byKey(
      const ValueKey<String>('catalog-open-filters'),
    );
    expect(filtersButton, findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    await _tapVisible(tester, filtersButton);

    final Finder sheet = find.byKey(
      const ValueKey<String>('catalog-filter-sheet'),
    );
    expect(sheet, findsOneWidget);

    final Finder inStock = find.descendant(
      of: sheet,
      matching: find.byKey(const ValueKey<String>('filter-in-stock')),
    );
    await _tapVisible(tester, inStock);
    expect(tester.widget<FilterChip>(inStock).selected, isTrue);

    await tester.tap(
      find.byKey(const ValueKey<String>('filter-sheet-show-results')),
    );
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);

    // The toolbar badge and active chips reflect the applied filter.
    expect(find.text('Filters (1)'), findsOneWidget);
    expect(find.text('Showing 20 of 59 products'), findsOneWidget);
    expect(find.text('In stock'), findsWidgets);
    final List<Product> inStockResults = _displayedProducts(tester);
    expect(inStockResults, hasLength(20));
    expect(inStockResults.every((Product product) => product.inStock), isTrue);

    // Reopen and reset from the sheet footer.
    await _tapVisible(tester, filtersButton);
    expect(sheet, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('filter-sheet-reset')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilterChip>(
            find.descendant(
              of: sheet,
              matching: find.byKey(const ValueKey<String>('filter-in-stock')),
            ),
          )
          .selected,
      isFalse,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('filter-sheet-show-results')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Showing 20 of 60 products'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
