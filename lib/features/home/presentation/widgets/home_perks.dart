import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_button.dart';

class _Perk {
  const _Perk(this.icon, this.title, this.subtitle);

  final IconData icon;
  final String title;
  final String subtitle;
}

const List<_Perk> _perks = <_Perk>[
  _Perk(
    Icons.local_shipping_outlined,
    'Free delivery over \$35',
    'On every eligible ShopZone order',
  ),
  _Perk(
    Icons.assignment_return_outlined,
    '30-day easy returns',
    'No-hassle refunds and replacements',
  ),
  _Perk(
    Icons.verified_user_outlined,
    'Secure checkout',
    'Encrypted payments on every order',
  ),
];

/// Compact strip of storefront service promises shown under the hero.
class HomePerkStrip extends StatelessWidget {
  const HomePerkStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 760;
          final double itemWidth = wide
              ? (constraints.maxWidth - AppSpacing.md * 2) / 3
              : constraints.maxWidth;
          return Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final _Perk perk in _perks)
                SizedBox(
                  width: itemWidth,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: Icon(
                          perk.icon,
                          size: 21,
                          color: AppColors.accentText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              perk.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            Text(
                              perk.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PromoCardData {
  const _PromoCardData({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.ctaLabel,
    required this.route,
    required this.icon,
    required this.colors,
    required this.iconColor,
    required this.outlineCta,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String ctaLabel;
  final String route;
  final IconData icon;
  final List<Color> colors;
  final Color iconColor;
  final bool outlineCta;
}

const List<_PromoCardData> _promoCards = <_PromoCardData>[
  _PromoCardData(
    eyebrow: 'DELIVERY PERK',
    title: 'Free delivery on orders over \$35',
    body:
        'From everyday essentials to big-ticket tech, your order ships free '
        'once the cart total reaches \$35.',
    ctaLabel: "Shop today's deals",
    route: AppRoutes.deals,
    icon: Icons.local_shipping_outlined,
    colors: <Color>[Color(0xFFFFF4DC), Color(0xFFFFE2AE)],
    iconColor: AppColors.accentText,
    outlineCta: false,
  ),
  _PromoCardData(
    eyebrow: 'SHOP WITH CONFIDENCE',
    title: 'A 30-day return window on everything',
    body:
        'Changed your mind? Start a return from your orders page and we will '
        'handle the rest, with no restocking fees.',
    ctaLabel: 'Browse departments',
    route: AppRoutes.categories,
    icon: Icons.assignment_return_outlined,
    colors: <Color>[Color(0xFFE3EEF7), Color(0xFFC6DEF1)],
    iconColor: Color(0xFF1D4E79),
    outlineCta: true,
  ),
];

/// Pair of wide editorial promo cards that break up the home product rows.
class HomePromoBand extends StatelessWidget {
  const HomePromoBand({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 820;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _PromoCard(data: _promoCards[0])),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: _PromoCard(data: _promoCards[1])),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PromoCard(data: _promoCards[0]),
            const SizedBox(height: AppSpacing.lg),
            _PromoCard(data: _promoCards[1]),
          ],
        );
      },
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.data});

  final _PromoCardData data;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: data.colors,
        ),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: AppRadius.mdAll,
              ),
              child: Icon(data.icon, size: 24, color: data.iconColor),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              data.eyebrow,
              style: AppTypography.eyebrow.copyWith(color: data.iconColor),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              data.title,
              style: textTheme.headlineSmall?.copyWith(height: 1.25),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              data.body,
              style: AppTypography.bodySecondary.copyWith(
                color: AppColors.textPrimary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ShopZoneButton(
              label: data.ctaLabel,
              variant: data.outlineCta
                  ? ShopZoneButtonVariant.outline
                  : ShopZoneButtonVariant.primary,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => context.go(data.route),
            ),
          ],
        ),
      ),
    );
  }
}
