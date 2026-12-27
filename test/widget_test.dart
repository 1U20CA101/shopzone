import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/router/app_routes.dart';

import 'helpers/test_app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('renders the Phase 2 preview inside the storefront chrome', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1440, 900));

    expect(find.text('PHASE 2 OF 8 · NAVIGATION SHELL'), findsOneWidget);
    expect(
      find.text('Everything you need.\nOne smarter place to shop.'),
      findsOneWidget,
    );
    expect(find.text('Storefront shell, Phase 2'), findsOneWidget);
    expect(find.text('Design tokens'), findsOneWidget);
    expect(find.text('Shared components'), findsOneWidget);

    // The real storefront chrome wraps the preview.
    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text('New York 10001'), findsOneWidget);
    expect(find.text('Account & Lists'), findsOneWidget);
    expect(find.text('Back to top'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a mobile viewport and scrolls to the footer', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(390, 844));

    expect(find.text('PHASE 2 OF 8 · NAVIGATION SHELL'), findsOneWidget);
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

  testWidgets('primary demo button gives SnackBar feedback', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 900));

    final Finder button = find.widgetWithText(ElevatedButton, 'Primary action');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Primary button tapped — SnackBar feedback works.'),
      findsOneWidget,
    );

    // Let the SnackBar timeout elapse so no timers remain at teardown.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('unknown routes show the branded 404 page and recover', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final Finder previewButton = find.text('Preview 404 page');
    await tester.ensureVisible(previewButton);
    await tester.pumpAndSettle();
    await tester.tap(previewButton);
    await tester.pumpAndSettle();

    expect(find.text('ERROR 404'), findsOneWidget);
    expect(find.text('We could not find that page.'), findsOneWidget);
    expect(find.text('Requested path: /missing-page'), findsOneWidget);

    await tester.tap(find.text('Back to ShopZone'));
    await tester.pumpAndSettle();

    expect(find.text('PHASE 2 OF 8 · NAVIGATION SHELL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps router state in sync across 404 and recovery', (
    WidgetTester tester,
  ) async {
    final SharedPreferences preferences = await createTestPreferences();
    await pumpShopZone(tester, preferences, viewport: const Size(1280, 800));

    final router = routerOf(tester);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);

    final Finder previewButton = find.text('Preview 404 page');
    await tester.ensureVisible(previewButton);
    await tester.pumpAndSettle();
    await tester.tap(previewButton);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/missing-page');

    await tester.tap(find.text('Back to ShopZone'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
  });
}
