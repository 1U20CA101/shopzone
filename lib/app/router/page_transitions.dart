import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/animations/app_animations.dart';

/// Shared page transition for ShopZone routes.
///
/// Pages fade in while settling a few pixels upward. Motion is skipped when
/// the platform requests reduced animations.
abstract final class AppPageTransitions {
  static CustomTransitionPage<void> build({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.name,
      child: child,
      transitionDuration: AppDurations.pageTransition,
      reverseTransitionDuration: AppDurations.fast,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            if (MediaQuery.disableAnimationsOf(context)) return child;

            final Animation<double> curved = animation.drive(
              CurveTween(curve: AppCurves.standard),
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: animation.drive(
                  Tween<Offset>(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: AppCurves.standard)),
                ),
                child: child,
              ),
            );
          },
    );
  }
}
