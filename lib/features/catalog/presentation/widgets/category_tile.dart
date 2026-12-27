import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/models/product_category.dart';
import 'product_image.dart';

/// Image-led department tile used in the home "Shop by department" grid.
///
/// The image fills the tile with a dark bottom vignette so the department name
/// always stays legible, whether the photo loads or the illustrated fallback
/// is shown.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.onTap,
    this.aspectRatio = 1.25,
  });

  /// Department shown on the tile.
  final ProductCategory category;

  /// Called when the tile is activated.
  final VoidCallback onTap;

  /// Width divided by height of the tile.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Shop ${category.name}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: AppRadius.mdAll,
            boxShadow: AppShadows.card,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.mdAll,
            child: Material(
              color: AppColors.surface,
              child: InkWell(
                onTap: onTap,
                mouseCursor: SystemMouseCursors.click,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(
                      url: category.imageUrl,
                      seed: category.id,
                      icon: category.icon,
                      semanticLabel: category.name,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.05),
                            Colors.black.withValues(alpha: 0.08),
                            Colors.black.withValues(alpha: 0.72),
                          ],
                          stops: const <double>[0, 0.45, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.sm,
                      bottom: AppSpacing.sm + 2,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rich department card used on the All Categories directory page.
///
/// Shows the image, name, tagline and a "Shop now" affordance inside one
/// tappable surface.
class CategoryShowcaseCard extends StatelessWidget {
  const CategoryShowcaseCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  /// Department displayed by the card.
  final ProductCategory category;

  /// Called when the card is activated.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.mdAll,
        child: Material(
          color: AppColors.surface,
          child: InkWell(
            onTap: onTap,
            mouseCursor: SystemMouseCursors.click,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ProductImage(
                    url: category.imageUrl,
                    seed: category.id,
                    icon: category.icon,
                    semanticLabel: category.name,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: Text(
                          category.tagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Text(
                            'Shop now',
                            style: AppTypography.link.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: AppColors.link,
                          ),
                        ],
                      ),
                    ],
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

/// Responsive grid of [CategoryTile]s laid out in equal-width rows.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onTap,
    this.spacing = AppSpacing.md,
  });

  /// Departments to render, in display order.
  final List<ProductCategory> categories;

  /// Called with the tapped department.
  final ValueChanged<ProductCategory> onTap;

  /// Gap between tiles horizontally and vertically.
  final double spacing;

  static int columnsForWidth(double width) {
    if (width < 480) return 2;
    if (width < 820) return 3;
    if (width < 1120) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = columnsForWidth(constraints.maxWidth);
        final List<Widget> rows = <Widget>[];
        for (int start = 0; start < categories.length; start += count) {
          final List<ProductCategory> row = categories.sublist(
            start,
            (start + count).clamp(0, categories.length),
          );
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < count; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  Expanded(
                    child: i < row.length
                        ? CategoryTile(
                            key: ValueKey<String>(row[i].id),
                            category: row[i],
                            onTap: () => onTap(row[i]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
          if (start + count < categories.length) {
            rows.add(SizedBox(height: spacing));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Shimmering placeholder matching the [CategoryGrid] layout.
class CategoryGridSkeleton extends StatelessWidget {
  const CategoryGridSkeleton({super.key, this.itemCount = 10});

  /// Number of tiles to render as placeholders.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = CategoryGrid.columnsForWidth(constraints.maxWidth);
        const double spacing = AppSpacing.md;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int start = 0; start < itemCount; start += count) ...[
              if (start > 0) const SizedBox(height: spacing),
              Row(
                children: [
                  for (int i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: spacing),
                    Expanded(
                      child: start + i < itemCount
                          ? const AspectRatio(
                              aspectRatio: 1.25,
                              child: ShimmerBox(borderRadius: AppRadius.mdAll),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
