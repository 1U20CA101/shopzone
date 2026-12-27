import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../../domain/models/product_category.dart';
import '../providers/catalog_providers.dart';
import '../widgets/category_tile.dart';

/// Directory of every department sold on ShopZone.
///
/// Each card opens that department's listing page. The page shares the
/// repository-backed category data with the home grid and navigation drawer.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  static int columnsForWidth(double width) {
    if (width < 640) return 1;
    if (width < 1024) return 2;
    if (width < 1280) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ProductCategory>> categories = ref.watch(
      categoriesProvider,
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return StorefrontLayout(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
        child: ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('SHOP BY DEPARTMENT', style: AppTypography.eyebrow),
              const SizedBox(height: AppSpacing.sm),
              Text('All Categories', style: textTheme.displaySmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Explore every department on ShopZone, from the latest '
                'electronics and everyday fashion to pantry staples and '
                'weekend reads.',
                style: AppTypography.bodySecondary.copyWith(fontSize: 15),
              ),
              const SizedBox(height: AppSpacing.xxl),
              categories.when(
                data: (List<ProductCategory> list) {
                  if (list.isEmpty) {
                    return ErrorStateView(
                      title: 'No departments yet',
                      message: 'Check back soon as new departments open.',
                      onRetry: () => ref.invalidate(categoriesProvider),
                    );
                  }
                  return _CategoriesShowcase(categories: list);
                },
                loading: () => const _CategoriesShowcaseSkeleton(),
                error: (Object error, StackTrace _) => ErrorStateView(
                  title: 'We could not load departments',
                  message: error is Failure ? error.message : null,
                  onRetry: () => ref.invalidate(categoriesProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesShowcase extends StatelessWidget {
  const _CategoriesShowcase({required this.categories});

  final List<ProductCategory> categories;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = CategoriesPage.columnsForWidth(constraints.maxWidth);
        const double spacing = AppSpacing.lg;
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
                  if (i > 0) const SizedBox(width: spacing),
                  Expanded(
                    child: i < row.length
                        ? CategoryShowcaseCard(
                            key: ValueKey<String>('category-${row[i].id}'),
                            category: row[i],
                            onTap: () =>
                                context.go(AppRoutes.category(row[i].id)),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
          if (start + count < categories.length) {
            rows.add(const SizedBox(height: spacing));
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

class _CategoriesShowcaseSkeleton extends StatelessWidget {
  const _CategoriesShowcaseSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = CategoriesPage.columnsForWidth(constraints.maxWidth);
        const double spacing = AppSpacing.lg;
        return Column(
          children: [
            for (int start = 0; start < 4; start += count) ...[
              if (start > 0) const SizedBox(height: spacing),
              Row(
                children: [
                  for (int i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: spacing),
                    const Expanded(
                      child: ShimmerBox(
                        height: 260,
                        borderRadius: AppRadius.mdAll,
                      ),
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
