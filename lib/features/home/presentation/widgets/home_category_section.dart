import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../catalog/domain/models/product_category.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/category_tile.dart';

/// Home section that lets shoppers browse every department.
class HomeCategorySection extends ConsumerWidget {
  const HomeCategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ProductCategory>> categories = ref.watch(
      categoriesProvider,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Shop by department',
          subtitle: 'Everyday essentials across ten curated departments.',
          actionLabel: 'See all categories',
          onAction: () => context.go(AppRoutes.categories),
        ),
        const SizedBox(height: AppSpacing.lg),
        categories.when(
          data: (List<ProductCategory> list) {
            if (list.isEmpty) return const SizedBox.shrink();
            return CategoryGrid(
              categories: list,
              onTap: (ProductCategory category) =>
                  context.go(AppRoutes.category(category.id)),
            );
          },
          loading: () => const CategoryGridSkeleton(),
          error: (Object error, StackTrace _) => ErrorStateView(
            title: 'We could not load departments',
            message: error is Failure ? error.message : null,
            compact: true,
            onRetry: () => ref.invalidate(categoriesProvider),
          ),
        ),
      ],
    );
  }
}
