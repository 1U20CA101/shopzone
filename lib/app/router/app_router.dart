import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/search/presentation/pages/search_preview_page.dart';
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
            child: SearchPreviewPage(
              query: state.uri.queryParameters['q'],
              categoryId: state.uri.queryParameters['category'],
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
            child: SectionPreviewPage(
              spec: departmentPreview(state.pathParameters['categoryId'] ?? ''),
            ),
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
