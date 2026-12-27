import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../shared/widgets/content_container.dart';

/// Navy header band shared by listing pages and search results.
///
/// Shows a breadcrumb trail, an optional icon badge, the page title with an
/// optional result count chip and a short description.
class CatalogHeader extends StatelessWidget {
  const CatalogHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.description,
    this.departmentId,
    this.icon,
    this.total,
    this.breadcrumbLabel,
  });

  /// Page heading, e.g. the department name or search query.
  final String title;

  /// Small uppercase kicker above the heading.
  final String? eyebrow;

  /// Optional supporting copy under the heading.
  final String? description;

  /// Department id used for the breadcrumb link, when known.
  final String? departmentId;

  /// Icon shown in the header badge.
  final IconData? icon;

  /// Result count shown in the pill next to the heading.
  final int? total;

  /// Label shown in the breadcrumb; defaults to [title].
  final String? breadcrumbLabel;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? kicker = eyebrow;
    final String? copy = description;
    final IconData? badgeIcon = icon;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryNavy, AppColors.secondaryNavy],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 2,
                runSpacing: 2,
                children: [
                  _Breadcrumb(
                    label: 'Home',
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: Colors.white60,
                  ),
                  if (departmentId != null &&
                      departmentId!.isNotEmpty) ...<Widget>[
                    _Breadcrumb(
                      label: 'Departments',
                      onTap: () => context.go(AppRoutes.categories),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 17,
                      color: Colors.white60,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      breadcrumbLabel ?? title,
                      style: AppTypography.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badgeIcon != null) ...<Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: AppRadius.mdAll,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Icon(
                        badgeIcon,
                        size: 26,
                        color: AppColors.accentYellow,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (kicker != null) ...<Widget>[
                          Text(
                            kicker.toUpperCase(),
                            style: AppTypography.badge.copyWith(
                              color: AppColors.accentYellow,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Text(
                              title,
                              style: textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            if (total != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: AppRadius.pillAll,
                                ),
                                child: Text(
                                  '$total ${total == 1 ? 'product' : 'products'}',
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (copy != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: Text(
                              copy,
                              style: AppTypography.inter(
                                fontSize: 14.5,
                                height: 1.5,
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverTappable(
      onTap: onTap,
      hoverColor: Colors.white.withValues(alpha: 0.08),
      borderRadius: AppRadius.xsAll,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      semanticLabel: label,
      child: Text(
        label,
        style: AppTypography.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.3,
          color: Colors.white.withValues(alpha: 0.86),
        ),
      ),
    );
  }
}
