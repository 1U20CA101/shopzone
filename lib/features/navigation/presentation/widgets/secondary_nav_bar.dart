import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/hover_tappable.dart';

/// Secondary navy navigation strip with quick shop links.
///
/// "All" opens the slide-out department menu; the quick links deep link to
/// their sections and highlight when active. On laptop and desktop a delivery
/// perk sits at the trailing edge.
class SecondaryNavBar extends StatelessWidget {
  const SecondaryNavBar({
    super.key,
    required this.onOpenMenu,
    required this.onNavigate,
    this.showPromo = false,
  });

  /// Opens the slide-out department menu.
  final VoidCallback onOpenMenu;

  /// Navigates to an in-app location.
  final ValueChanged<String> onNavigate;

  /// Shows the free-delivery message on wide layouts.
  final bool showPromo;

  static const List<({String label, String path})> _quickLinks =
      <({String label, String path})>[
        (label: 'Deals', path: AppRoutes.deals),
        (label: 'Best Sellers', path: AppRoutes.bestSellers),
        (label: 'New Arrivals', path: AppRoutes.newArrivals),
        (label: 'Wishlist', path: AppRoutes.wishlist),
      ];

  @override
  Widget build(BuildContext context) {
    final ScreenSize size = Responsive.sizeOf(context);
    final bool compact = size == ScreenSize.mobile;
    final double height = compact ? 40 : 44;
    final double gutter = Responsive.value<double>(
      context,
      mobile: 12,
      tablet: 20,
      laptop: 28,
      desktop: 36,
    );
    final String location = GoRouterState.of(context).uri.path;

    return Material(
      color: AppColors.secondaryNavy,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.only(left: gutter - 6, right: 6),
                child: Row(
                  children: [
                    _AllMenuButton(height: height, onTap: onOpenMenu),
                    for (final ({String label, String path}) link
                        in _quickLinks)
                      _QuickLink(
                        label: link.label,
                        height: height,
                        active: location == link.path,
                        onTap: () => onNavigate(link.path),
                      ),
                  ],
                ),
              ),
            ),
            if (showPromo)
              Padding(
                padding: EdgeInsets.only(right: gutter),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 18,
                      color: AppColors.accentYellow,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Free delivery on orders over \$35',
                      style: AppTypography.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AllMenuButton extends StatelessWidget {
  const _AllMenuButton({required this.height, required this.onTap});

  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: HoverTappable(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xs)),
        hoverColor: const Color(0x1FFFFFFF),
        splashColor: const Color(0x33FFFFFF),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        semanticLabel: 'Open all departments menu',
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_rounded, size: 20, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                'All',
                style: AppTypography.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.label,
    required this.height,
    required this.active,
    required this.onTap,
  });

  final String label;
  final double height;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: HoverTappable(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xs)),
        hoverColor: const Color(0x1FFFFFFF),
        splashColor: const Color(0x33FFFFFF),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.inter(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  height: 1.2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 18,
                height: 2,
                decoration: BoxDecoration(
                  color: active ? AppColors.accentOrange : Colors.transparent,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
