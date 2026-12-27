import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/domain/models/product_query.dart';
import '../../features/catalog/presentation/pages/categories_page.dart';
import '../../features/catalog/presentation/pages/product_details_page.dart';
import '../../features/catalog/presentation/pages/product_listing_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/search/presentation/pages/search_results_page.dart';
import '../../features/wishlist/presentation/pages/wishlist_page.dart';
import 'app_routes.dart';
import 'not_found_page.dart';
import 'page_transitions.dart';
import 'section_preview_page.dart';
import 'section_previews.dart';

/// The application's [GoRouter] instance.
///
/// Created once per [ProviderScope] and disposed with it. Each phase registers
/// its screens here using the route constants from [AppRoutes]. Until a
/// section is implemented, its route renders a [SectionPreviewPage] so every
/// header, drawer and footer link leads somewhere real.
final appRouterProvider = Provider<GoRouter>((Ref ref) {
  // Keep the browser address bar in sync with imperative `context.go` calls so
  // deep links, refreshes and the browser back button always match the screen.
  GoRouter.optionURLReflectsImperativeAPIs = true;

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        name: RouteNames.home,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const HomePage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: RouteNames.search,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: SearchResultsPage(
              query: state.uri.queryParameters['q'],
              categoryId: state.uri.queryParameters['category'],
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.categories,
        name: RouteNames.categories,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const CategoriesPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.products,
        name: RouteNames.products,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const ProductListingPage(
              title: 'All Products',
              eyebrow: 'Shop everything',
              description:
                  'Browse every product across all ten departments on '
                  'ShopZone, from everyday essentials to standout upgrades.',
              icon: Icons.storefront_outlined,
              baseQuery: ProductQuery(),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.productDetailsPattern,
        name: RouteNames.productDetails,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: ProductDetailsPage(
              productId: state.pathParameters['productId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.categoryPattern,
        name: RouteNames.category,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: CategoryListingPage(
              categoryId: state.pathParameters['categoryId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.deals,
        name: RouteNames.deals,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const ProductListingPage(
              title: "Today's Deals",
              eyebrow: 'Deal days',
              description:
                  'Limited-time prices on shopper favourites across every '
                  'department. New deals drop regularly, so grab them while '
                  'they last.',
              icon: Icons.local_offer_outlined,
              baseQuery: ProductQuery(
                onSaleOnly: true,
                sort: ProductSort.biggestDiscount,
              ),
              emptyTitle: 'No active deals right now',
              emptyMessage:
                  'New deals drop regularly. Browse all products while you '
                  'wait for the next round of savings.',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bestSellers,
        name: RouteNames.bestSellers,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const ProductListingPage(
              title: 'Best Sellers',
              eyebrow: 'Shopper favourites',
              description:
                  'The products shoppers are buying and loving the most '
                  'across ShopZone, ranked by popularity and ratings.',
              icon: Icons.trending_up_rounded,
              baseQuery: ProductQuery(sort: ProductSort.bestSelling),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.newArrivals,
        name: RouteNames.newArrivals,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const ProductListingPage(
              title: 'New Arrivals',
              eyebrow: 'Just landed',
              description:
                  'Fresh products that just landed on ShopZone, newest first, '
                  'across electronics, home, fashion, books and more.',
              icon: Icons.auto_awesome_outlined,
              baseQuery: ProductQuery(sort: ProductSort.newest),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        name: RouteNames.cart,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const CartPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        name: RouteNames.wishlist,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return AppPageTransitions.build(
            state: state,
            child: const WishlistPage(),
          );
        },
      ),
      for (final SectionPreviewSpec spec in kSectionPreviews)
        GoRoute(
          path: spec.path,
          name: spec.name,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return AppPageTransitions.build(
              state: state,
              child: SectionPreviewPage(spec: spec),
            );
          },
        ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) {
      return NotFoundPage(location: state.uri.path);
    },
  );

  ref.onDispose(router.dispose);
  return router;
});
