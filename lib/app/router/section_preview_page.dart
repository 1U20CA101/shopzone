import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/shopzone_button.dart';
import '../../features/navigation/presentation/widgets/storefront_layout.dart';
import '../../shared/widgets/content_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_routes.dart';
import 'section_previews.dart';

/// Branded placeholder screen for sections that arrive in a later phase.
///
/// It renders inside the full storefront chrome so the header, search,
/// department menu and footer remain usable while previewing an upcoming
/// section.
class SectionPreviewPage extends StatelessWidget {
  const SectionPreviewPage({super.key, required this.spec});

  /// Section metadata describing what is shown.
  final SectionPreviewSpec spec;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return StorefrontLayout(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
        child: ContentContainer(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      spec.icon,
                      size: 30,
                      color: AppColors.accentText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    spec.eyebrow,
                    textAlign: TextAlign.center,
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    spec.title,
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    spec.description,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySecondary.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Planned for ${spec.phase}',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final String item in spec.highlights)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 17,
                                    color: AppColors.success,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      ShopZoneButton(
                        label: 'Back to ShopZone',
                        leadingIcon: Icons.home_outlined,
                        onPressed: () => context.go(AppRoutes.home),
                      ),
                      ShopZoneButton(
                        label: 'Search products',
                        variant: ShopZoneButtonVariant.outline,
                        leadingIcon: Icons.search_rounded,
                        onPressed: () => context.go(AppRoutes.search),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
