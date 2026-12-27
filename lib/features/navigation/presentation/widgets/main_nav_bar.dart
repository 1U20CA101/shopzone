import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import 'cart_action.dart';
import 'deliver_to_button.dart';
import 'header_action.dart';
import 'nav_search_bar.dart';

/// Primary navy header bar: brand, delivery location, search and account
/// actions.
///
/// Roomy laptops and desktops use a single row. Narrower laptops, tablets
/// and phones use two rows so the search field always gets the full width,
/// progressively revealing delivery, labels and orders as space allows.
class MainNavBar extends StatelessWidget {
  const MainNavBar({
    super.key,
    required this.onOpenMenu,
    required this.onNavigate,
    required this.onPickLocation,
  });

  /// Opens the slide-out department menu.
  final VoidCallback onOpenMenu;

  /// Navigates to an in-app location.
  final ValueChanged<String> onNavigate;

  /// Opens the delivery location picker.
  final VoidCallback onPickLocation;

  /// Single-row width threshold. Narrower laptops use the two-row compact
  /// layout so the search field always keeps a comfortable amount of room.
  static const double singleRowMinWidth = 1180;

  @override
  Widget build(BuildContext context) {
    final ScreenSize size = Responsive.sizeOf(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool wide =
        size == ScreenSize.desktop ||
        (size == ScreenSize.laptop && screenWidth >= singleRowMinWidth);
    final double gutter = Responsive.value<double>(
      context,
      mobile: 12,
      tablet: 20,
      laptop: 28,
      desktop: 36,
    );

    if (wide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
        child: Row(
          children: [
            _LogoButton(
              onTap: () => onNavigate(AppRoutes.home),
              size: size == ScreenSize.desktop ? 32 : 29,
            ),
            const SizedBox(width: AppSpacing.xs),
            DeliverToButton(onPressed: onPickLocation),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: NavSearchBar()),
            const SizedBox(width: AppSpacing.xs),
            _AccountButton(
              showLabels: true,
              onTap: () => onNavigate(AppRoutes.login),
            ),
            _OrdersButton(onTap: () => onNavigate(AppRoutes.orders)),
            CartAction(onPressed: () => onNavigate(AppRoutes.cart)),
          ],
        ),
      );
    }

    return _CompactMainBar(
      gutter: gutter,
      onOpenMenu: onOpenMenu,
      onNavigate: onNavigate,
      onPickLocation: onPickLocation,
    );
  }
}

class _CompactMainBar extends StatelessWidget {
  const _CompactMainBar({
    required this.gutter,
    required this.onOpenMenu,
    required this.onNavigate,
    required this.onPickLocation,
  });

  final double gutter;
  final VoidCallback onOpenMenu;
  final ValueChanged<String> onNavigate;
  final VoidCallback onPickLocation;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.sizeOf(context) == ScreenSize.mobile;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool showLabels = width >= 720;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 6 : 12,
                4,
                isMobile ? 8 : 12,
                0,
              ),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    HeaderNavButton(
                      onTap: onOpenMenu,
                      icon: Icons.menu_rounded,
                      iconSize: 26,
                      tooltip: 'Open menu',
                    ),
                    _LogoButton(
                      onTap: () => onNavigate(AppRoutes.home),
                      size: 28,
                    ),
                    const Spacer(),
                    if (width >= 700)
                      DeliverToButton(onPressed: onPickLocation),
                    _AccountButton(
                      showLabels: showLabels,
                      onTap: () => onNavigate(AppRoutes.login),
                    ),
                    if (width >= 800)
                      _OrdersButton(onTap: () => onNavigate(AppRoutes.orders)),
                    CartAction(
                      onPressed: () => onNavigate(AppRoutes.cart),
                      showLabel: !isMobile,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 10),
              child: NavSearchBar(compact: isMobile),
            ),
          ],
        );
      },
    );
  }
}

class _LogoButton extends StatelessWidget {
  const _LogoButton({required this.onTap, required this.size});

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'ShopZone home',
      child: HoverTappable(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xs)),
        hoverColor: const Color(0x1FFFFFFF),
        splashColor: const Color(0x33FFFFFF),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        semanticLabel: 'ShopZone, go to home',
        child: ShopZoneLogo(size: size, onDark: true),
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton({required this.showLabels, required this.onTap});

  final bool showLabels;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HeaderNavButton(
      onTap: onTap,
      icon: Icons.person_outline_rounded,
      iconSize: 24,
      headline: showLabels ? 'Hello, sign in' : null,
      title: showLabels ? 'Account & Lists' : null,
      tooltip: showLabels ? null : 'Account and lists',
      semanticLabel: showLabels ? null : 'Hello, sign in. Account and lists',
    );
  }
}

class _OrdersButton extends StatelessWidget {
  const _OrdersButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HeaderNavButton(
      onTap: onTap,
      headline: 'Returns',
      title: '& Orders',
      semanticLabel: 'Returns and orders',
    );
  }
}
