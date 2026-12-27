import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import 'main_nav_bar.dart';
import 'secondary_nav_bar.dart';

/// Two-level storefront header: the navy primary bar above the secondary
/// quick-link strip, wrapped in the top safe area.
class StorefrontHeader extends StatelessWidget {
  const StorefrontHeader({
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

  @override
  Widget build(BuildContext context) {
    final ScreenSize size = Responsive.sizeOf(context);
    final bool showPromo =
        size == ScreenSize.laptop || size == ScreenSize.desktop;

    return Material(
      color: AppColors.primaryNavy,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MainNavBar(
              onOpenMenu: onOpenMenu,
              onNavigate: onNavigate,
              onPickLocation: onPickLocation,
            ),
            SecondaryNavBar(
              onOpenMenu: onOpenMenu,
              onNavigate: onNavigate,
              showPromo: showPromo,
            ),
          ],
        ),
      ),
    );
  }
}
