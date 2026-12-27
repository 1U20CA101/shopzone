import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../providers/catalog_providers.dart';
import '../widgets/catalog_header.dart';
import '../widgets/catalog_results_view.dart';
import '../widgets/product_card.dart';

/// Shared storefront listing used by department, collection and deal pages.
///
/// Renders a [CatalogHeader] and a [CatalogResultsView] with live filters,
/// sort, pagination and a department picker (unless the route pins a single
/// department, as `/category/:categoryId` does).
class ProductListingPage extends StatelessWidget {
  const ProductListingPage({
    super.key,
    required this.title,
    required this.baseQuery,
    this.eyebrow,
    this.description,
    this.departmentId,
    this.icon,
    this.emptyTitle = 'No products found',
    this.emptyMessage =
        'We could not find any products matching this collection yet. '
        'Try another department or check back soon.',
  });

  /// Page heading, e.g. the department name.
  final String title;

  /// Small uppercase kicker above the heading.
  final String? eyebrow;

  /// Optional supporting copy under the heading.
  final String? description;

  /// Department id used for the breadcrumb link, when known.
  final String? departmentId;

  /// Icon shown in the header badge.
  final IconData? icon;

  /// Query scope and locked filters applied to every request.
  final ProductQuery baseQuery;

  /// Headline shown when the query returns no products.
  final String emptyTitle;

  /// Supporting copy for the empty state.
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final String? department = departmentId;
    final bool pinnedDepartment = department != null && department.isNotEmpty;
    return StorefrontLayout(
      child: CatalogResultsView(
        baseQuery: baseQuery,
        emptyTitle: emptyTitle,
        emptyMessage: emptyMessage,
        showDepartmentFilter: !pinnedDepartment,
        headerBuilder: (BuildContext context, int? total) => CatalogHeader(
          title: title,
          eyebrow: eyebrow,
          description: description,
          departmentId: departmentId,
          icon: icon,
          total: total,
        ),
      ),
    );
  }
}

/// `/category/:categoryId` listing resolved from the catalog repository.
///
/// Shows a clear not-found state with recovery links when the id is unknown,
/// instead of silently rendering an empty page.
class CategoryListingPage extends ConsumerWidget {
  const CategoryListingPage({super.key, required this.categoryId});

  /// Department id from the route.
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ProductCategory>> categories = ref.watch(
      categoriesProvider,
    );

    return categories.when(
      loading: () => const _CategoryLoading(),
      error: (Object error, StackTrace _) => _UnknownCategory(
        title: 'We could not load this department',
        message: error is Failure
            ? error.message
            : 'Please check your connection and try again.',
        onRetry: () => ref.invalidate(categoriesProvider),
      ),
      data: (List<ProductCategory> list) {
        ProductCategory? category;
        for (final ProductCategory item in list) {
          if (item.id == categoryId) {
            category = item;
            break;
          }
        }
        if (category == null) {
          final NavDepartment? fallback = navDepartmentById(categoryId);
          return _UnknownCategory(
            title: 'Department not found',
            message: fallback != null
                ? '${fallback.label} is not available right now. Browse all '
                      'departments to keep shopping.'
                : 'We could not find a department called "$categoryId". '
                      'Browse all departments to keep shopping.',
          );
        }
        final ProductCategory resolved = category;
        return ProductListingPage(
          title: resolved.name,
          eyebrow: resolved.tagline,
          description:
              'Shop ${resolved.name} at ShopZone. Every item ships from '
              'ShopZone with easy 30-day returns.',
          departmentId: resolved.id,
          icon: resolved.icon,
          baseQuery: ProductQuery(categoryId: resolved.id),
          emptyTitle: 'Nothing in ${resolved.name} yet',
          emptyMessage:
              'New products land in this department regularly. Browse all '
              'products or check back soon.',
        );
      },
    );
  }
}

class _CategoryLoading extends StatelessWidget {
  const _CategoryLoading();

  @override
  Widget build(BuildContext context) {
    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 176,
            color: AppColors.secondaryNavy,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: const ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerBox(width: 160, height: 12),
                  SizedBox(height: AppSpacing.lg),
                  ShimmerBox(width: 260, height: 30),
                  SizedBox(height: 12),
                  ShimmerBox(width: 380, height: 14),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const ContentContainer(child: ProductGridSkeleton(itemCount: 10)),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }
}

class _UnknownCategory extends StatelessWidget {
  const _UnknownCategory({
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return StorefrontLayout(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
        child: ContentContainer(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ErrorStateView(
                    title: title,
                    message: message,
                    onRetry: onRetry,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ShopZoneButton(
                        label: 'Browse departments',
                        leadingIcon: Icons.grid_view_outlined,
                        onPressed: () => context.go(AppRoutes.categories),
                      ),
                      ShopZoneButton(
                        label: 'Back to ShopZone',
                        variant: ShopZoneButtonVariant.outline,
                        leadingIcon: Icons.home_outlined,
                        onPressed: () => context.go(AppRoutes.home),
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
