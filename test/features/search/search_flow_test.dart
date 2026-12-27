import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';
import 'package:shopzone/core/constants/storage_keys.dart';

import '../../helpers/test_app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('submitting a query opens results preview and saves history', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final Finder field = find.byKey(const Key('nav-search-field'));
    await tester.enterText(field, '  wireless headphones  ');
    await tester.pump();
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    final Uri uri = routerOf(tester).routeInformationProvider.value.uri;
    expect(uri.path, AppRoutes.search);
    expect(uri.queryParameters, <String, String>{'q': 'wireless headphones'});
    expect(find.text('Results for “wireless headphones”'), findsOneWidget);
    expect(
      find.textContaining('Searching every department on ShopZone'),
      findsOneWidget,
    );
    expect(find.byType(InputChip), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.text('wireless headphones'),
      ),
      findsOneWidget,
    );

    // The search bar mirrors the committed query from the URL.
    expect(
      tester.widget<TextField>(field).controller!.text,
      'wireless headphones',
    );

    final List<Object?>? stored = jsonDecode(
      preferences.getString(StorageKeys.recentSearches)!,
    ) as List<Object?>?;
    expect(stored, <String>['wireless headphones']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('department picker scopes the query in URL, bar and results', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final Finder picker = find.byKey(const Key('nav-search-department'));
    await tester.tap(picker);
    await tester.pumpAndSettle();
    expect(find.text('All departments'), findsOneWidget);
    await tester.tap(find.text('Electronics').last);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: picker, matching: find.text('Electronics')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('nav-search-field')),
      'headphones',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final Uri uri = routerOf(tester).routeInformationProvider.value.uri;
    expect(uri.path, AppRoutes.search);
    expect(uri.queryParameters['q'], 'headphones');
    expect(uri.queryParameters['category'], 'electronics');
    expect(find.text('Results for “headphones”'), findsOneWidget);
    expect(
      find.textContaining('Searching Electronics for “headphones”'),
      findsOneWidget,
    );

    // The rebuilt bar mirrors both the query and the department from the URL.
    expect(
      find.descendant(
        of: find.byKey(const Key('nav-search-department')),
        matching: find.text('Electronics'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('nav-search-field')))
          .controller!
          .text,
      'headphones',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty submit explains what to do and keeps focus', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Type a product, brand or category to search.'),
      findsOneWidget,
    );
    expect(
      routerOf(tester).routeInformationProvider.value.uri.path,
      AppRoutes.home,
    );
    final TextField field = tester.widget<TextField>(
      find.byKey(const Key('nav-search-field')),
    );
    expect(field.focusNode!.hasFocus, isTrue);

    // An empty query with a department browses that department instead.
    await tester.tap(find.byKey(const Key('nav-search-department')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Books').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(
      routerOf(tester).routeInformationProvider.value.uri.path,
      '/category/books',
    );
    expect(find.textContaining('Shop Books at ShopZone'), findsOneWidget);

    // Let any SnackBar timer elapse so no timers remain at teardown.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('clear button empties the field and keeps focus', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final Finder field = find.byKey(const Key('nav-search-field'));
    await tester.enterText(field, 'smart watch');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, 'smart watch');

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.byTooltip('Clear search'), findsNothing);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    expect(
      routerOf(tester).routeInformationProvider.value.uri.path,
      AppRoutes.home,
    );
  });

  testWidgets('recent searches can be re-run, removed and cleared', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences(
      <String, Object>{
        StorageKeys.recentSearches: jsonEncode(<String>[
          'laptop',
          'running shoes',
        ]),
      },
    );
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));
    final router = routerOf(tester);

    // Open the search page directly (the header search bar always submits a
    // query, so the empty search screen is reached by URL).
    router.go(AppRoutes.search);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.search);
    expect(find.text('Search ShopZone'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(2));

    // Re-run a saved search from its chip.
    await tester.tap(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.text('laptop'),
      ),
    );
    await tester.pumpAndSettle();
    final Uri uri = router.routeInformationProvider.value.uri;
    expect(uri.path, AppRoutes.search);
    expect(uri.queryParameters['q'], 'laptop');
    expect(find.text('Results for “laptop”'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('nav-search-field')))
          .controller!
          .text,
      'laptop',
    );

    // Remove one saved search.
    await tester.tap(find.byTooltip('Remove running shoes'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.text('running shoes'),
      ),
      findsNothing,
    );
    expect(find.byType(InputChip), findsOneWidget);

    // Clear the rest.
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
    expect(find.textContaining('No recent searches yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
