import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import '../../domain/models/delivery_location.dart';
import '../../domain/models/nav_department.dart';
import '../providers/navigation_providers.dart';

const Color _drawerHeaderText = Color(0xFFD5DBDB);

/// Slide-out department menu opened from the header's menu button, the
/// secondary bar's "All" button, or an edge swipe.
class CategoryDrawer extends ConsumerWidget {
  const CategoryDrawer({
    super.key,
    required this.onClose,
    required this.onNavigate,
    required this.onChangeLocation,
  });

  /// Closes the drawer.
  final VoidCallback onClose;

  /// Closes the drawer and navigates to an in-app location.
  final ValueChanged<String> onNavigate;

  /// Closes the drawer and opens the delivery location picker.
  final VoidCallback onChangeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<NavDepartment> departments = ref.watch(navDepartmentsProvider);
    final DeliveryLocation location = ref.watch(deliveryLocationProvider);

    return Drawer(
      width: 320,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.primaryNavy,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ShopZoneLogo(size: 28, onDark: true),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close menu',
                        onPressed: onClose,
                        icon: const Icon(Icons.close_rounded),
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _DrawerHeaderAction(
                    icon: Icons.location_on_outlined,
                    iconColor: AppColors.accentYellow,
                    title: 'Deliver to',
                    value: location.shortLabel,
                    semanticLabel:
                        'Deliver to ${location.fullLabel}. Change delivery '
                        'location',
                    onTap: onChangeLocation,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  _DrawerHeaderAction(
                    icon: Icons.person_outline_rounded,
                    iconColor: Colors.white,
                    title: 'Hello, sign in',
                    value: 'Account & Lists',
                    semanticLabel: 'Hello, sign in. Account and lists',
                    onTap: () => onNavigate(AppRoutes.login),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DrawerSectionLabel('Shop by department'),
                    for (final NavDepartment department in departments)
                      _DrawerItem(
                        icon: department.icon,
                        label: department.label,
                        onTap: () =>
                            onNavigate(AppRoutes.category(department.id)),
                      ),
                    const Divider(
                      height: AppSpacing.xxl,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                    ),
                    const _DrawerSectionLabel('Help & settings'),
                    _DrawerItem(
                      icon: Icons.local_offer_outlined,
                      label: 'Deals',
                      onTap: () => onNavigate(AppRoutes.deals),
                    ),
                    _DrawerItem(
                      icon: Icons.trending_up_rounded,
                      label: 'Best Sellers',
                      onTap: () => onNavigate(AppRoutes.bestSellers),
                    ),
                    _DrawerItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Your Orders',
                      onTap: () => onNavigate(AppRoutes.orders),
                    ),
                    _DrawerItem(
                      icon: Icons.favorite_border_rounded,
                      label: 'Your Wishlist',
                      onTap: () => onNavigate(AppRoutes.wishlist),
                    ),
                    _DrawerItem(
                      icon: Icons.support_agent_outlined,
                      label: 'Customer Service',
                      onTap: () => onNavigate(AppRoutes.contact),
                    ),
                    _DrawerItem(
                      icon: Icons.info_outline_rounded,
                      label: 'About ShopZone',
                      onTap: () => onNavigate(AppRoutes.about),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeaderAction extends StatelessWidget {
  const _DrawerHeaderAction({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverTappable(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xs)),
      hoverColor: const Color(0x1FFFFFFF),
      splashColor: const Color(0x33FFFFFF),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      semanticLabel: semanticLabel,
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.inter(
                    fontSize: 11.5,
                    height: 1.25,
                    color: _drawerHeaderText,
                  ),
                ),
                Text(
                  value,
                  style: AppTypography.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  const _DrawerSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        label,
        style: AppTypography.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverTappable(
      onTap: onTap,
      hoverColor: AppColors.surfaceMuted,
      splashColor: const Color(0x1F0F1111),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 21, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Text(
              label,
              style: AppTypography.inter(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                height: 1.3,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFF9AA1A1),
          ),
        ],
      ),
    );
  }
}
