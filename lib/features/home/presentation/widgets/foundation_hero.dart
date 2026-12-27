import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import '../../../../shared/widgets/content_container.dart';

/// Hero section for the Phase 2 storefront shell preview.
///
/// Introduces the navigation work and offers three working actions: open the
/// search page, scroll to the component gallery and exercise the router's 404
/// fallback.
class FoundationHero extends StatelessWidget {
  const FoundationHero({
    super.key,
    required this.onOpenSearch,
    required this.onExplore,
    required this.onPreviewNotFound,
  });

  /// Opens the search destination.
  final VoidCallback onOpenSearch;

  /// Scrolls the page down to the shared component gallery.
  final VoidCallback onExplore;

  /// Navigates to a non-existent route to preview the 404 page.
  final VoidCallback onPreviewNotFound;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.xl,
      ),
      child: ContentContainer(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 900;
            final Widget copy = _HeroCopy(
              textTheme: textTheme,
              wide: wide,
              onOpenSearch: onOpenSearch,
              onExplore: onExplore,
              onPreviewNotFound: onPreviewNotFound,
            );

            if (!wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  copy,
                  const SizedBox(height: AppSpacing.xxl),
                  const _ShellPanel(),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: copy),
                const SizedBox(width: AppSpacing.huge),
                const Expanded(flex: 5, child: _ShellPanel()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.textTheme,
    required this.wide,
    required this.onOpenSearch,
    required this.onExplore,
    required this.onPreviewNotFound,
  });

  final TextTheme textTheme;
  final bool wide;
  final VoidCallback onOpenSearch;
  final VoidCallback onExplore;
  final VoidCallback onPreviewNotFound;

  @override
  Widget build(BuildContext context) {
    final TextStyle? headlineStyle =
        (wide ? textTheme.displayLarge : textTheme.displaySmall)?.copyWith(
          fontSize: wide ? 44 : 32,
          height: 1.08,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 3,
              decoration: const BoxDecoration(
                color: AppColors.accentOrange,
                borderRadius: AppRadius.pillAll,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                'PHASE 2 OF 8 · NAVIGATION SHELL',
                style: AppTypography.eyebrow,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Everything you need.\nOne smarter place to shop.',
          style: headlineStyle,
        ),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Text(
            'The storefront shell is live: a two-level header with delivery '
            'location, department search and cart access, a slide-out '
            'category menu and a complete footer — responsive from phone to '
            'desktop.',
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            ShopZoneButton(
              label: 'Search the catalog',
              leadingIcon: Icons.search_rounded,
              onPressed: onOpenSearch,
            ),
            ShopZoneButton(
              label: 'Explore the system',
              variant: ShopZoneButtonVariant.outline,
              trailingIcon: Icons.arrow_downward_rounded,
              onPressed: onExplore,
            ),
            ShopZoneButton(
              label: 'Preview 404 page',
              variant: ShopZoneButtonVariant.text,
              leadingIcon: Icons.explore_off_outlined,
              onPressed: onPreviewNotFound,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Next: Phase 3 adds the product catalog, home sections and product '
          'cards.',
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

/// Dark brand panel shown beside (or beneath) the hero copy.
class _ShellPanel extends StatelessWidget {
  const _ShellPanel();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    const List<String> highlights = <String>[
      'Two-level nav',
      'Smart search',
      'Category drawer',
      'Storefront footer',
    ];

    return Container(
      constraints: const BoxConstraints(minHeight: 320),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.secondaryNavy, AppColors.primaryNavy],
        ),
        borderRadius: AppRadius.xlAll,
        boxShadow: AppShadows.raised,
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentOrange.withValues(alpha: 0.2),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -30,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentYellow.withValues(alpha: 0.1),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopZoneLogo(size: 36, onDark: true),
                const SizedBox(height: AppSpacing.xxxl),
                Text(
                  'Built for the way you shop.',
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'A two-level navigation bar, department search, slide-out '
                  'menu and full footer — working together on every screen '
                  'size.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final String label in highlights)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: AppRadius.smAll,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Text(
                          label,
                          style: AppTypography.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
