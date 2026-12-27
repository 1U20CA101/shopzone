import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/app/app.dart';
import 'package:shopzone/app/router/app_router.dart';
import 'package:shopzone/core/storage/storage_service.dart';
import 'package:shopzone/features/catalog/presentation/widgets/product_image.dart';
import 'package:shopzone/features/home/presentation/widgets/hero_carousel.dart';

/// Creates a mocked [SharedPreferences] instance for tests.
Future<SharedPreferences> createTestPreferences([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

/// Builds the real ShopZone app around a test [SharedPreferences] instance.
Widget buildTestApp(
  SharedPreferences preferences, {
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(preferences),
      // Product photos are real network images in production; tests exercise
      // the deterministic illustrated fallback instead so no HTTP requests
      // leave the test binding.
      networkImagesEnabledProvider.overrideWithValue(false),
      // The hero carousel is tested with its autoplay timer disabled by
      // default so periodic timers never outlive a test.
      heroAutoplayEnabledProvider.overrideWithValue(false),
      ...overrides,
    ],
    child: const App(),
  );
}

/// Pumps the app at [viewport] and lets bundled fonts finish loading.
///
/// Font loading is real async work, so a short `runAsync` turn lets it settle
/// before assertions and prevents stray frame callbacks after test teardown.
Future<void> pumpShopZone(
  WidgetTester tester,
  SharedPreferences preferences, {
  Size viewport = const Size(1440, 900),
  double devicePixelRatio = 1,
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(buildTestApp(preferences, overrides: overrides));
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
  await tester.pumpAndSettle();
}

/// Reads the live [GoRouter] from the running app.
GoRouter routerOf(WidgetTester tester) {
  return ProviderScope.containerOf(tester.element(find.byType(App)))
      .read(appRouterProvider);
}

/// The single vertical page scroll view that wraps header, content and footer.
final Finder pageScrollFinder = find.byWidgetPredicate(
  (Widget widget) =>
      widget is SingleChildScrollView &&
      widget.scrollDirection == Axis.vertical,
);

/// The vertical scrollable owned by the page's [SingleChildScrollView].
final Finder _pageScrollableFinder = find.descendant(
  of: pageScrollFinder,
  matching: find.byWidgetPredicate(
    (Widget widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  ),
);

/// Current vertical scroll offset of the storefront page.
double pageScrollOffset(WidgetTester tester) {
  return tester.state<ScrollableState>(_pageScrollableFinder).position.pixels;
}

/// Jumps the storefront page straight to its bottom, as if scrolled there.
Future<void> scrollPageToBottom(WidgetTester tester) async {
  final ScrollableState scrollable = tester.state<ScrollableState>(
    _pageScrollableFinder,
  );
  scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
  await tester.pumpAndSettle();
}
