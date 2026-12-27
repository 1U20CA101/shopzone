import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../providers/catalog_providers.dart';
import 'catalog_filter_panel.dart';
import 'product_card.dart';

/// Builds the page header band, receiving the current result total (or `null`
/// while loading) so the header can show a live count chip.
typedef CatalogHeaderBuilder = Widget Function(
  BuildContext context,
  int? total,
);

/// Filterable, sortable and paginated catalog results.
///
/// Used by department listings, collection pages ("Today's Deals", "Best
/// Sellers", "New Arrivals"), the all-products page and search results. It owns
/// the active narrowing filters and sort order (derived from [baseQuery]) while
/// every page request still flows through [productQueryProvider].
///
/// On large screens filters live in a sticky-looking sidebar; on tablet and
/// mobile they open in a bottom sheet from the toolbar's "Filters" button.
class CatalogResultsView extends ConsumerStatefulWidget {
  const CatalogResultsView({
    super.key,
    required this.baseQuery,
    this.headerBuilder,
    this.leading,
    this.emptyTitle = 'No products found',
    this.emptyMessage =
        'We could not find any products matching this collection yet. '
        'Try another department or check back soon.',
    this.emptyActionLabel,
    this.emptyAction,
    this.showDepartmentFilter = false,
    this.pageSize = 20,
  });

  /// Scope applied to every request: search text, fixed department, default
  /// sort and any locked filters (for example `onSaleOnly` on the deals page).
  final ProductQuery baseQuery;

  /// Optional header band rendered above the results.
  final CatalogHeaderBuilder? headerBuilder;

  /// Optional content rendered above the toolbar inside the content container
  /// (used by search results for the recent-searches history).
  final Widget? leading;

  /// Headline shown when the query returns no products.
  final String emptyTitle;

  /// Supporting copy for the empty state.
  final String emptyMessage;

  /// Overrides the default "Browse all products" action when nothing matches
  /// and no narrowing filter is active.
  final String? emptyActionLabel;

  /// Handler paired with [emptyActionLabel].
  final VoidCallback? emptyAction;

  /// Whether to offer a department picker inside the filter panel. Used by
  /// pages whose scope is not already pinned to one department.
  final bool showDepartmentFilter;

  /// Maximum number of products fetched per page.
  final int pageSize;

  @override
  ConsumerState<CatalogResultsView> createState() => _CatalogResultsViewState();
}

class _CatalogResultsViewState extends ConsumerState<CatalogResultsView> {
  late ProductQuery _query;
  int _requestedPages = 1;
  ProductFacets _facets = ProductFacets.empty;
  bool _hasData = false;

  @override
  void initState() {
    super.initState();
    _query = widget.baseQuery;
  }

  @override
  void didUpdateWidget(covariant CatalogResultsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.baseQuery != widget.baseQuery) {
      _query = widget.baseQuery;
      _requestedPages = 1;
      _facets = ProductFacets.empty;
    } else if (oldWidget.pageSize != widget.pageSize) {
      _requestedPages = 1;
    }
  }

  void _setQuery(ProductQuery next) {
    if (next == _query) return;
    setState(() {
      _query = next;
      _requestedPages = 1;
    });
  }

  void _clearFilters() {
    _setQuery(widget.baseQuery);
  }

  void _loadMore() {
    if (!mounted) return;
    setState(() => _requestedPages++);
  }

  bool get _categoryFilterActive =>
      widget.showDepartmentFilter &&
      (_query.categoryId ?? '').isNotEmpty &&
      _query.categoryId != widget.baseQuery.categoryId;

  int get _activeFilterCount =>
      _query.activeFilterCount + (_categoryFilterActive ? 1 : 0);

  Future<void> _openFilterSheet() async {
    final ProductQuery initialQuery = _query;
    final ProductFacets facets = _facets;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        return _FilterSheet(
          key: const ValueKey<String>('catalog-filter-sheet'),
          initialQuery: initialQuery,
          baseQuery: widget.baseQuery,
          facets: facets,
          showDepartmentFilter: widget.showDepartmentFilter,
          loading: !_hasData,
          onChanged: _setQuery,
        );
      },
    );
  }

  List<_ActiveFilter> _buildActiveFilters(List<ProductCategory> categories) {
    final List<_ActiveFilter> filters = <_ActiveFilter>[];
    if (_categoryFilterActive) {
      final String? id = _query.categoryId;
      String label = id ?? '';
      for (final ProductCategory category in categories) {
        if (category.id == id) {
          label = category.name;
          break;
        }
      }
      filters.add(
        _ActiveFilter(
          label: 'Department: $label',
          onRemove: () => _setQuery(
            _query.copyWith(categoryId: widget.baseQuery.categoryId),
          ),
        ),
      );
    }
    final List<String> brands = _query.brands.toList()..sort();
    for (final String brand in brands) {
      filters.add(
        _ActiveFilter(
          label: 'Brand: $brand',
          onRemove: () {
            final Set<String> next = Set<String>.of(_query.brands)
              ..remove(brand);
            _setQuery(_query.copyWith(brands: next));
          },
        ),
      );
    }
    if (_query.minPrice != null || _query.maxPrice != null) {
      filters.add(
        _ActiveFilter(
          label: 'Price: ${priceFilterLabel(_query.minPrice, _query.maxPrice)}',
          onRemove: () =>
              _setQuery(_query.copyWith(minPrice: null, maxPrice: null)),
        ),
      );
    }
    final double? minRating = _query.minRating;
    if (minRating != null && minRating > 0) {
      filters.add(
        _ActiveFilter(
          label: ratingFilterLabel(minRating),
          onRemove: () => _setQuery(_query.copyWith(minRating: null)),
        ),
      );
    }
    if (_query.onSaleOnly) {
      filters.add(
        _ActiveFilter(
          label: 'On sale',
          onRemove: () => _setQuery(_query.copyWith(onSaleOnly: false)),
        ),
      );
    }
    if (_query.inStockOnly) {
      filters.add(
        _ActiveFilter(
          label: 'In stock',
          onRemove: () => _setQuery(_query.copyWith(inStockOnly: false)),
        ),
      );
    }
    return filters;
  }

  @override
  Widget build(BuildContext context) {
    final List<AsyncValue<ProductPage>> pages = <AsyncValue<ProductPage>>[
      for (int page = 1; page <= _requestedPages; page++)
        ref.watch(
          productQueryProvider(
            _query.copyWith(page: page, pageSize: widget.pageSize),
          ),
        ),
    ];

    final AsyncValue<ProductPage> first = pages.first;
    final bool hasData = first.hasValue;
    _hasData = hasData;
    final Object? error = first.hasError ? first.error : null;
    if (hasData) {
      // Keep the last known facets on screen while the next filtered page
      // loads so the filter options never flicker away.
      _facets = first.value!.facets;
    }
    final List<Product> products = <Product>[
      for (final AsyncValue<ProductPage> page in pages) ...?page.value?.items,
    ];
    final int total = first.value?.total ?? 0;
    final bool loadingMore = pages.length > 1 && pages.last.isLoading;
    final bool hasMore = hasData && products.length < total;
    final int activeCount = _activeFilterCount;
    final List<ProductCategory> categories =
        ref.watch(categoriesProvider).value ?? const <ProductCategory>[];

    final Widget resultsSection;
    if (error != null) {
      resultsSection = ErrorStateView(
        title: 'We could not load these products',
        message: error is Failure ? error.message : null,
        onRetry: () => ref.invalidate(
          productQueryProvider(
            _query.copyWith(page: 1, pageSize: widget.pageSize),
          ),
        ),
      );
    } else if (!hasData) {
      resultsSection = const ProductGridSkeleton(itemCount: 10);
    } else if (products.isEmpty) {
      final bool narrowed = activeCount > 0;
      resultsSection = EmptyStateView(
        icon: Icons.inventory_2_outlined,
        title: widget.emptyTitle,
        message: narrowed
            ? 'No products match the selected filters. Clear them to see '
                  'everything in this collection again.'
            : widget.emptyMessage,
        actionLabel: narrowed
            ? 'Clear filters'
            : (widget.emptyActionLabel ?? 'Browse all products'),
        onAction: narrowed
            ? _clearFilters
            : (widget.emptyAction ?? () => context.go(AppRoutes.products)),
      );
    } else {
      resultsSection = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
      );
    }

    final List<_ActiveFilter> activeFilters = _buildActiveFilters(categories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.headerBuilder != null)
          widget.headerBuilder!(context, hasData ? total : null),
        const SizedBox(height: AppSpacing.xl),
        ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.leading != null) ...<Widget>[
                widget.leading!,
                const SizedBox(height: AppSpacing.xxl),
              ],
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool wide = constraints.maxWidth >= 1024;
                  final Widget mainColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ResultsToolbar(
                        total: total,
                        shown: products.length,
                        hasData: hasData,
                        sort: _query.sort,
                        activeFilterCount: activeCount,
                        wide: wide,
                        onSortChanged: (ProductSort sort) =>
                            _setQuery(_query.copyWith(sort: sort)),
                        onOpenFilters: wide ? null : _openFilterSheet,
                      ),
                      if (activeFilters.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.md),
                        _ActiveFilterChips(
                          filters: activeFilters,
                          onClearAll: _clearFilters,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      resultsSection,
                    ],
                  );
                  if (!wide) return mainColumn;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 252,
                        child: CatalogFilterPanel(
                          query: _query,
                          facets: _facets,
                          showDepartmentFilter: widget.showDepartmentFilter,
                          loading: !hasData,
                          onChanged: _setQuery,
                          onReset: _clearFilters,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(child: mainColumn),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveFilter {
  const _ActiveFilter({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;
}

class _ActiveFilterChips extends StatelessWidget {
  const _ActiveFilterChips({required this.filters, required this.onClearAll});

  final List<_ActiveFilter> filters;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final _ActiveFilter filter in filters)
          Chip(
            key: ValueKey<String>('active-filter-${filter.label}'),
            label: Text(filter.label),
            onDeleted: filter.onRemove,
            deleteButtonTooltipMessage: 'Remove ${filter.label}',
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            labelStyle: AppTypography.caption.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            backgroundColor: AppColors.accentSoft,
            side: const BorderSide(color: AppColors.border),
            deleteIconColor: AppColors.textSecondary,
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          ),
        TextButton(
          key: const ValueKey<String>('active-filters-clear'),
          onPressed: onClearAll,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Clear all'),
        ),
      ],
    );
  }
}

class _ResultsToolbar extends StatelessWidget {
  const _ResultsToolbar({
    required this.total,
    required this.shown,
    required this.hasData,
    required this.sort,
    required this.activeFilterCount,
    required this.wide,
    required this.onSortChanged,
    required this.onOpenFilters,
  });

  final int total;
  final int shown;
  final bool hasData;
  final ProductSort sort;
  final int activeFilterCount;
  final bool wide;
  final ValueChanged<ProductSort> onSortChanged;
  final VoidCallback? onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final String countLabel = !hasData
        ? ''
        : total == 1
        ? 'Showing 1 product'
        : 'Showing $shown of $total products';

    Widget buildSortControl({required bool compact}) {
      final Widget dropdown = DropdownButtonHideUnderline(
        child: DropdownButton<ProductSort>(
          key: const ValueKey<String>('catalog-sort'),
          value: sort,
          isDense: true,
          isExpanded: compact,
          itemHeight: 48,
          borderRadius: AppRadius.mdAll,
          icon: const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(
              Icons.expand_more_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          style: AppTypography.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: AppColors.textPrimary,
          ),
          items: <DropdownMenuItem<ProductSort>>[
            for (final ProductSort option in ProductSort.values)
              DropdownMenuItem<ProductSort>(
                value: option,
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (ProductSort? value) {
            if (value != null) onSortChanged(value);
          },
        ),
      );

      return Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (!compact) ...<Widget>[
              Text(
                'Sort by:',
                style: AppTypography.caption.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            if (compact)
              Expanded(child: dropdown)
            else
              Flexible(child: dropdown),
          ],
        ),
      );
    }

    final Widget? filtersButton = wide || onOpenFilters == null
        ? null
        : ShopZoneButton(
            key: const ValueKey<String>('catalog-open-filters'),
            label: activeFilterCount > 0
                ? 'Filters ($activeFilterCount)'
                : 'Filters',
            leadingIcon: Icons.tune_rounded,
            variant: ShopZoneButtonVariant.outline,
            dense: true,
            onPressed: onOpenFilters,
          );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact = constraints.maxWidth < 640;
        final Widget countText = Text(
          countLabel,
          style: AppTypography.caption.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (countLabel.isNotEmpty) ...<Widget>[
                countText,
                const SizedBox(height: AppSpacing.sm),
              ],
              Row(
                children: [
                  Expanded(child: buildSortControl(compact: true)),
                  if (filtersButton != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    filtersButton,
                  ],
                ],
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: countText),
            buildSortControl(compact: false),
            if (filtersButton != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              filtersButton,
            ],
          ],
        );
      },
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    super.key,
    required this.initialQuery,
    required this.baseQuery,
    required this.facets,
    required this.showDepartmentFilter,
    required this.loading,
    required this.onChanged,
  });

  final ProductQuery initialQuery;
  final ProductQuery baseQuery;
  final ProductFacets facets;
  final bool showDepartmentFilter;
  final bool loading;
  final ValueChanged<ProductQuery> onChanged;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ProductQuery _query = widget.initialQuery;

  bool get _canReset =>
      _query.hasActiveFilters ||
      (widget.showDepartmentFilter &&
          ((_query.categoryId ?? '').isNotEmpty &&
              _query.categoryId != widget.baseQuery.categoryId));

  void _apply(ProductQuery next) {
    setState(() => _query = next);
    widget.onChanged(next);
  }

  void _reset() {
    setState(() => _query = widget.baseQuery);
    widget.onChanged(widget.baseQuery);
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.sizeOf(context).height * 0.86;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Container(
              width: 40,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.border,
                borderRadius: AppRadius.pillAll,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.xl,
              ),
              child: CatalogFilterPanel(
                query: _query,
                facets: widget.facets,
                showDepartmentFilter: widget.showDepartmentFilter,
                loading: widget.loading,
                onChanged: _apply,
                onReset: _reset,
                embedded: true,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ShopZoneButton(
                    key: const ValueKey<String>('filter-sheet-reset'),
                    label: 'Reset',
                    variant: ShopZoneButtonVariant.outline,
                    onPressed: _canReset ? _reset : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: ShopZoneButton(
                    key: const ValueKey<String>('filter-sheet-show-results'),
                    label: 'Show results',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
