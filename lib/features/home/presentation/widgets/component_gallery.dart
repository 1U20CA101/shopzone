import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import '../../../../shared/widgets/price_tag.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/section_header.dart';

/// Phase 1 interactive showcase of the shared component library.
class ComponentGallery extends StatelessWidget {
  const ComponentGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Shared components',
          subtitle: 'Reusable building blocks, wired to the theme and ready for the storefront.',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final int columns = width >= 1080 ? 3 : (width >= 660 ? 2 : 1);
            const double spacing = AppSpacing.lg;
            final double cardWidth =
                (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(width: cardWidth, child: const _ButtonsCard()),
                SizedBox(width: cardWidth, child: const _CommerceAtomsCard()),
                SizedBox(width: cardWidth, child: const _BrandSurfacesCard()),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ButtonsCard extends StatelessWidget {
  const _ButtonsCard();

  static void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return _GalleryCard(
      title: 'Buttons',
      subtitle:
          'One component covers emphasis, outline, text and disabled states.',
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ShopZoneButton(
            label: 'Primary action',
            onPressed: () => _notify(
              context,
              'Primary button tapped — SnackBar feedback works.',
            ),
          ),
          ShopZoneButton(
            label: 'Accent',
            variant: ShopZoneButtonVariant.accent,
            onPressed: () => _notify(context, 'Accent button tapped.'),
          ),
          ShopZoneButton(
            label: 'Outline',
            variant: ShopZoneButtonVariant.outline,
            onPressed: () => _notify(context, 'Outline button tapped.'),
          ),
          ShopZoneButton(
            label: 'Text',
            variant: ShopZoneButtonVariant.text,
            onPressed: () => _notify(context, 'Text button tapped.'),
          ),
          const ShopZoneButton(label: 'Disabled'),
        ],
      ),
    );
  }
}

class _CommerceAtomsCard extends StatelessWidget {
  const _CommerceAtomsCard();

  @override
  Widget build(BuildContext context) {
    return const _GalleryCard(
      title: 'Commerce atoms',
      subtitle:
          'Price, discount and rating display for product cards and details.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PriceTag(price: 129.99, originalPrice: 179.99, showSavings: true),
          SizedBox(height: AppSpacing.xl),
          RatingStars(
            rating: 4.6,
            size: 20,
            reviewCount: 1284,
            showValue: true,
          ),
          SizedBox(height: AppSpacing.sm + 2),
          RatingStars(rating: 3.5, size: 18, showValue: true),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              _StatusDot(),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'In stock — ships within 24 hours',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _BrandSurfacesCard extends StatelessWidget {
  const _BrandSurfacesCard();

  @override
  Widget build(BuildContext context) {
    return const _GalleryCard(
      title: 'Brand on surfaces',
      subtitle: 'The ShopZone mark adapts to light cards and the navy header.',
      child: Column(
        children: [
          _LogoSurface(
            backgroundColor: AppColors.pageBackground,
            onDark: false,
          ),
          SizedBox(height: AppSpacing.md),
          _LogoSurface(backgroundColor: AppColors.primaryNavy, onDark: true),
        ],
      ),
    );
  }
}

class _LogoSurface extends StatelessWidget {
  const _LogoSurface({required this.backgroundColor, required this.onDark});

  final Color backgroundColor;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.mdAll,
      ),
      alignment: Alignment.center,
      child: ShopZoneLogo(size: 30, onDark: onDark),
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: const Color(0x140F1111)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
