import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../catalog/domain/models/product_query.dart';
import '../../../catalog/presentation/widgets/catalog_header.dart';
import '../../../catalog/presentation/widgets/catalog_results_view.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../navigation/presentation/providers/navigation_providers.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../providers/recent_searches_provider.dart';

/// Search destination that combines the query scope from the URL with the
/// repository-backed catalog query, filters, sorting and recent searches.
class SearchResultsPage extends ConsumerWidget {
  const SearchResultsPage({super.key, this.query, this.categoryId});

  /// Search text from the `q` query parameter.
  final String? query;

  /// Department id from the `category` query parameter.
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String cleanedQuery = query?.trim() ?? '';
    final String? scopeCategory =
        categoryId == null || categoryId!.trim().isEmpty ? null : categoryId;
    final List<NavDepartment> departments = ref.watch(navDepartmentsProvider);

    NavDepartment? department;
    for (final NavDepartment candidate in departments) {
      if (candidate.id == scopeCategory) department = candidate;
    }

    final String title = cleanedQuery.isEmpty
        ? 'Search ShopZone'
        : 'Results for “$cleanedQuery”';
    final Widget header = CatalogHeader(
      title: title,
      eyebrow: cleanedQuery.isEmpty ? 'Search' : 'Search results',
      description: _subtitle(cleanedQuery, department),
      icon: Icons.search_rounded,
      breadcrumbLabel: 'Search',
    );
    const Widget recentSearches = _RecentSearchesSection();

    // Without a query or department there is nothing to search yet, so the
    // page explains how to start and offers broad entry points.
    if (cleanedQuery.isEmpty && scopeCategory == null) {
      return StorefrontLayout(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpacing.xxl),
            const ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  recentSearches,
                  SizedBox(height: AppSpacing.xxl),
                  _SearchPrompt(),
                  SizedBox(height: AppSpacing.huge),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return StorefrontLayout(
      child: CatalogResultsView(
        baseQuery: ProductQuery(
          search: cleanedQuery.isEmpty ? null : cleanedQuery,
          categoryId: scopeCategory,
        ),
        showDepartmentFilter: false,
        leading: recentSearches,
        headerBuilder: (BuildContext context, int? total) => header,
        emptyTitle: cleanedQuery.isEmpty
            ? 'Nothing in this department yet'
            : 'No results for “$cleanedQuery”',
        emptyMessage: cleanedQuery.isEmpty
            ? 'New products land in this department regularly. Try another '
                  'department or browse all products.'
            : 'We could not find products matching “$cleanedQuery”. Try a '
                  'different spelling, remove a filter or search a broader '
                  'term.',
      ),
    );
  }

  String _subtitle(String cleanedQuery, NavDepartment? department) {
    if (cleanedQuery.isEmpty) {
      if (department != null) {
        return 'Browsing ${department.label}. Type in the search bar above to '
            'search within this department.';
      }
      return 'Type in the search bar above to search across every department '
          'on ShopZone.';
    }
    if (department != null) {
      return 'Searching ${department.label} for “$cleanedQuery”. Every '
          'department is searched when no department is selected.';
    }
    return 'Searching every department on ShopZone for “$cleanedQuery”.';
  }
}

/// Persisted recent-search history with one-tap re-run and removal.
class _RecentSearchesSection extends ConsumerWidget {
  const _RecentSearchesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<String> recent = ref.watch(recentSearchesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Recent searches', style: textTheme.titleLarge),
            ),
            if (recent.isNotEmpty)
              TextButton(
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clear(),
                child: const Text('Clear history'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'No recent searches yet. Submit a search from the bar '
                    'above and it will be saved here on this device.',
                    style: AppTypography.caption.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final String term in recent)
                InputChip(
                  avatar: const Icon(
                    Icons.history_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  label: Text(term),
                  onPressed: () =>
                      context.go(AppRoutes.searchResults(query: term)),
                  onDeleted: () =>
                      ref.read(recentSearchesProvider.notifier).remove(term),
                  deleteButtonTooltipMessage: 'Remove $term',
                  tooltip: 'Search again for $term',
                ),
            ],
          ),
      ],
    );
  }
}

/// Guidance card shown on an empty `/search` visit before any query is typed.
class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: AppRadius.mdAll,
            ),
            child: const Icon(
              Icons.search_rounded,
              size: 22,
              color: AppColors.accentText,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search across every department',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Type a product, brand or category in the search bar above '
                  'to see matching products from every ShopZone department.',
                  style: AppTypography.bodySecondary.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ShopZoneButton(
                      label: 'Browse all products',
                      leadingIcon: Icons.storefront_outlined,
                      dense: true,
                      onPressed: () => context.go(AppRoutes.products),
                    ),
                    ShopZoneButton(
                      label: 'Browse departments',
                      variant: ShopZoneButtonVariant.outline,
                      leadingIcon: Icons.grid_view_outlined,
                      dense: true,
                      onPressed: () => context.go(AppRoutes.categories),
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
