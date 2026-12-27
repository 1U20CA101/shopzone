import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../domain/models/delivery_location.dart';
import '../../domain/models/footer_section.dart';
import '../providers/navigation_providers.dart';
import 'footer_sections.dart';

/// Full storefront footer: "Back to top" band, link directory and legal bar.
///
/// Desktop shows a brand block beside three link columns, tablets show the
/// brand above three columns, and phones collapse the link groups into
/// accordions so the footer stays compact.
class StorefrontFooter extends ConsumerWidget {
  const StorefrontFooter({
    super.key,
    required this.onBackToTop,
    required this.onNavigate,
  });

  /// Smoothly scrolls the page back to the top.
  final VoidCallback onBackToTop;

  /// Navigates to an in-app location.
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DeliveryLocation location = ref.watch(deliveryLocationProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BackToTopBar(onTap: onBackToTop),
        Material(
          color: AppColors.secondaryNavy,
          child: SizedBox(
            width: double.infinity,
            child: ContentContainer(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xxxl + AppSpacing.xs,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double width = constraints.maxWidth;
                    final Widget brand = FooterBrand(
                      locationLabel: location.shortLabel,
                    );

                    if (width >= 860) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 4, child: brand),
                          const SizedBox(width: AppSpacing.xxl),
                          for (final FooterSection section
                              in kFooterSections) ...<Widget>[
                            const SizedBox(width: AppSpacing.xxl),
                            Expanded(
                              flex: 3,
                              child: FooterLinkColumn(
                                section: section,
                                onNavigate: onNavigate,
                              ),
                            ),
                          ],
                        ],
                      );
                    }

                    if (width >= 560) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          brand,
                          const SizedBox(height: AppSpacing.xxxl),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              for (
                                int i = 0;
                                i < kFooterSections.length;
                                i++
                              ) ...<Widget>[
                                if (i > 0) const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: FooterLinkColumn(
                                    section: kFooterSections[i],
                                    onNavigate: onNavigate,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        brand,
                        const SizedBox(height: AppSpacing.xl),
                        for (final FooterSection section in kFooterSections)
                          FooterAccordionSection(
                            section: section,
                            onNavigate: onNavigate,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        _FooterBottomBar(onNavigate: onNavigate),
      ],
    );
  }
}

class _BackToTopBar extends StatelessWidget {
  const _BackToTopBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.footerBand,
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: HoverTappable(
          onTap: onTap,
          hoverColor: const Color(0xFF485769),
          splashColor: const Color(0x33FFFFFF),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_upward_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'Back to top',
                  style: AppTypography.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterBottomBar extends StatelessWidget {
  const _FooterBottomBar({required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.footerBottom,
      child: SizedBox(
        width: double.infinity,
        child: ContentContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xxl,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                const ShopZoneLogo(size: 22, onDark: true),
                Text(
                  '© 2026 ShopZone Commerce. All rights reserved.',
                  textAlign: TextAlign.center,
                  style: AppTypography.inter(
                    fontSize: 12,
                    height: 1.35,
                    color: const Color(0xFFB9C0C5),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 0,
                  runSpacing: 2,
                  children: <Widget>[
                    FooterLinkButton(
                      label: 'Privacy Policy',
                      onTap: () => onNavigate(AppRoutes.privacyPolicy),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Text(
                        '·',
                        style: AppTypography.inter(
                          fontSize: 12,
                          color: const Color(0xFF8E979E),
                        ),
                      ),
                    ),
                    FooterLinkButton(
                      label: 'Terms of Use',
                      onTap: () => onNavigate(AppRoutes.terms),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
