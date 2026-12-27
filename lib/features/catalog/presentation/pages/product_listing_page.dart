import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../providers/catalog_providers.dart';
import '../widgets/product_card.dart';

/// Shared storefront listing used by department, collection and deal pages.
///
/// Loads successive pages from [productQueryProvider] and lets the shopper
/// append more results without leaving the page. Filtering and sorting
/// controls build on the same query contract.
class ProductListingPage extends ConsumerStatefulWidget {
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

  /// Query applied to every page request.
  final ProductQuery baseQuery;

  /// Headline shown when the query returns no products.
  final String emptyTitle;

  /// Supporting copy for the empty state.
  final String emptyMessage;

  @override
  ConsumerState<ProductListingPage> createState() => _ProductListingPageState();
}

class _ProductListingPageState extends ConsumerState<ProductListingPage> {
  int _requestedPages = 1;

  @override
  void didUpdateWidget(covariant ProductListingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.baseQuery != widget.baseQuery ||
        oldWidget.title != widget.title) {
      _requestedPages = 1;
    }
  }

  void _loadMore() {
    if (!mounted) return;
    setState(() => _requestedPages++);
  }

  @override
  Widget build(BuildContext context) {
    final List<AsyncValue<ProductPage>> pages = <AsyncValue<ProductPage>>[
      for (int page = 1; page <= _requestedPages; page++)
        ref.watch(
          productQueryProvider(
            widget.baseQuery.copyWith(page: page, pageSize: 20),
          ),
        ),
    ];

    final AsyncValue<ProductPage> first = pages.first;
    final bool hasData = first.hasValue;
    final Object? error = first.hasError ? first.error : null;

    final List<Product> products = <Product>[
      for (final AsyncValue<ProductPage> page in pages) ...?page.value?.items,
    ];
    final int total = first.value?.total ?? 0;
    final bool loadingMore = pages.length > 1 && pages.last.isLoading;
    final bool hasMore = hasData && products.length < total;

    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ListingHeader(
            title: widget.title,
            eyebrow: widget.eyebrow,
            description: widget.description,
            departmentId: widget.departmentId,
            icon: widget.icon,
            total: hasData ? total : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          ContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null)
                  ErrorStateView(
                    title: 'We could not load these products',
                    message: error is Failure ? error.message : null,
                    onRetry: () => ref.invalidate(
                      productQueryProvider(
                        widget.baseQuery.copyWith(page: 1, pageSize: 20),
                      ),
                    ),
                  )
                else if (!hasData)
                  const ProductGridSkeleton(itemCount: 10)
                else if (products.isEmpty)
                  EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: widget.emptyTitle,
                    message: widget.emptyMessage,
                    actionLabel: 'Browse all products',
                    onAction: () => context.go(AppRoutes.products),
                  )
                else ...<Widget>[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          total == 1
                              ? 'Showing 1 product'
                              : 'Showing ${products.length} of $total products',
                          style: AppTypography.caption.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ProductGrid(products: products),
                  if (hasMore) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    Center(
                      child: ShopZoneButton(
                        label: loadingMore
                            ? 'Loading more products'
                            : 'Show more products',
                        variant: ShopZoneButtonVariant.outline,
                        trailingIcon: Icons.expand_more_rounded,
                        isLoading: loadingMore,
                        onPressed: loadingMore ? null : _loadMore,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: AppSpacing.huge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingHeader extends StatelessWidget {
  const _ListingHeader({
    required this.title,
    required this.departmentId,
    this.eyebrow,
    this.description,
    this.icon,
    this.total,
  });

  final String title;
  final String? eyebrow;
  final String? description;
  final String? departmentId;
  final IconData? icon;
  final int? total;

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
                      title,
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
