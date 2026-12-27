import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/animations/fade_slide_in.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../widgets/component_gallery.dart';
import '../widgets/design_token_gallery.dart';
import '../widgets/foundation_hero.dart';
import '../widgets/phase_two_highlights.dart';

/// Temporary storefront landing screen for the Phase 2 review.
///
/// Renders inside the real storefront chrome (header, department drawer and
/// footer) and previews what was added in Phase 2 alongside the design system
/// and shared widget gallery. Phase 3 replaces this screen with the real
/// ShopZone home page.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _missingRoute = '/missing-page';
  final GlobalKey _componentsKey = GlobalKey();

  void _scrollToComponents() {
    final BuildContext? target = _componentsKey.currentContext;
    if (target == null) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      target,
      alignment: 0.04,
      duration: reduceMotion ? Duration.zero : AppDurations.slow,
      curve: AppCurves.standard,
    );
  }

  void _openMissingRoute() {
    context.go(_missingRoute);
  }

  void _openSearch() {
    context.go(AppRoutes.search);
  }

  @override
  Widget build(BuildContext context) {
    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(
            child: FoundationHero(
              onOpenSearch: _openSearch,
              onExplore: _scrollToComponents,
              onPreviewNotFound: _openMissingRoute,
            ),
          ),
          const FadeSlideIn(
            delay: Duration(milliseconds: 80),
            child: ContentContainer(child: PhaseTwoHighlights()),
          ),
          const SizedBox(height: AppSpacing.section),
          const FadeSlideIn(
            delay: Duration(milliseconds: 120),
            child: ContentContainer(child: DesignTokenGallery()),
          ),
          const SizedBox(height: AppSpacing.section),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: ContentContainer(
              child: ComponentGallery(key: _componentsKey),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }
}
