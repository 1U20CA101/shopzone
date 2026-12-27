import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_query.dart';
import '../providers/catalog_providers.dart';

/// A named price bucket offered by the catalog filter panel.
typedef PriceBracket = ({String label, double? min, double? max});

/// Price buckets in ascending order. Selecting one sets its inclusive bounds.
const List<PriceBracket> kPriceBrackets = <PriceBracket>[
  (label: 'Under \$25', min: null, max: 25),
  (label: '\$25 to \$50', min: 25, max: 50),
  (label: '\$50 to \$100', min: 50, max: 100),
  (label: '\$100 to \$200', min: 100, max: 200),
  (label: '\$200 & above', min: 200, max: null),
];

/// Minimum rating choices shown under "Customer rating".
const List<double> kRatingOptions = <double>[4, 3, 2];

/// Whether [query] currently applies the bounds of [bracket].
bool matchesPriceBracket(ProductQuery query, PriceBracket bracket) {
  return query.minPrice == bracket.min && query.maxPrice == bracket.max;
}

/// Human-readable label for the active price bounds.
String priceFilterLabel(double? minPrice, double? maxPrice) {
  for (final PriceBracket bracket in kPriceBrackets) {
    if (bracket.min == minPrice && bracket.max == maxPrice) {
      return bracket.label;
    }
  }
  if (minPrice != null && maxPrice != null) {
    return '${_money(minPrice)} to ${_money(maxPrice)}';
  }
  if (minPrice != null) return '${_money(minPrice)} & above';
  return 'Under ${_money(maxPrice ?? 0)}';
}

/// Label for a minimum-rating filter, e.g. "4 stars & up".
String ratingFilterLabel(double rating) {
  final String value = rating == rating.roundToDouble()
      ? rating.toInt().toString()
      : rating.toStringAsFixed(1);
  return '$value stars & up';
}

String _money(double value) {
  if (value == value.roundToDouble()) return '\$${value.toInt()}';
  return '\$${value.toStringAsFixed(2)}';
}

/// Filter controls shared by the desktop sidebar and the mobile filter sheet.
///
/// Every control edits an immutable [ProductQuery] and reports the next query
/// through [onChanged]. Options for brands come from [facets] of the current
/// search scope so shoppers only ever see choices that exist.
class CatalogFilterPanel extends ConsumerWidget {
  const CatalogFilterPanel({
    super.key,
    required this.query,
    required this.facets,
    required this.onChanged,
    required this.onReset,
    this.showDepartmentFilter = false,
    this.embedded = false,
    this.loading = false,
  });

  /// Current query with every applied filter and sort.
  final ProductQuery query;

  /// Facets available for the current scope.
  final ProductFacets facets;

  /// Called with the next query whenever a filter is toggled.
  final ValueChanged<ProductQuery> onChanged;

  /// Clears every narrowing filter.
  final VoidCallback onReset;

  /// Whether to offer a department picker inside the panel.
  final bool showDepartmentFilter;

  /// When true the panel renders without its own card decoration (used in the
  /// mobile bottom sheet).
  final bool embedded;

  /// Whether facets are still loading for the current scope. Shows brand
  /// placeholders only while loading; a loaded scope with no brands simply
  /// shows that there is nothing to pick.
  final bool loading;

  bool get _canReset =>
      query.hasActiveFilters ||
      (showDepartmentFilter && (query.categoryId ?? '').isNotEmpty);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ProductCategory> categories =
        ref.watch(categoriesProvider).value ?? const <ProductCategory>[];
    final String? categoryId = query.categoryId;
    final String? selectedDepartment = categoryId == null || categoryId.isEmpty
        ? null
        : categoryId;

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Filters',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_canReset && !embedded)
              TextButton(
                key: const ValueKey<String>('filter-reset'),
                onPressed: onReset,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reset'),
              ),
          ],
        ),
        if (showDepartmentFilter && categories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          _FilterSection(
            title: 'Department',
            children: [
              _chip(
                key: const ValueKey<String>('filter-department-all'),
                label: 'All departments',
                selected: selectedDepartment == null,
                onTap: () {
                  if (selectedDepartment != null) {
                    onChanged(query.copyWith(categoryId: null));
                  }
                },
              ),
              for (final ProductCategory category in categories)
                _chip(
                  key: ValueKey<String>('filter-department-${category.id}'),
                  label: category.name,
                  selected: selectedDepartment == category.id,
                  onTap: () {
                    if (selectedDepartment != category.id) {
                      onChanged(query.copyWith(categoryId: category.id));
                    }
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _FilterSection(
          title: 'Brand',
          children: facets.brands.isEmpty
              ? (loading
                    ? <Widget>[
                        for (int i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: ShimmerBox(
                              width: 84 + 28.0 * i,
                              height: 30,
                              borderRadius: AppRadius.smAll,
                            ),
                          ),
                      ]
                    : <Widget>[
                        Text(
                          'No brands available for this selection.',
                          style: AppTypography.caption.copyWith(fontSize: 12.5),
                        ),
                      ])
              : <Widget>[
                  for (final String brand in facets.brands)
                    _chip(
                      key: ValueKey<String>('filter-brand-$brand'),
                      label: brand,
                      selected: query.brands.contains(brand),
                      onTap: () {
                        final Set<String> next = Set<String>.of(query.brands);
                        if (!next.add(brand)) next.remove(brand);
                        onChanged(query.copyWith(brands: next));
                      },
                    ),
                ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _FilterSection(
          title: 'Price',
          children: [
            for (final PriceBracket bracket in kPriceBrackets)
              _chip(
                key: ValueKey<String>('filter-price-${bracket.label}'),
                label: bracket.label,
                selected: matchesPriceBracket(query, bracket),
                onTap: () {
                  final bool active = matchesPriceBracket(query, bracket);
                  onChanged(
                    query.copyWith(
                      minPrice: active ? null : bracket.min,
                      maxPrice: active ? null : bracket.max,
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _FilterSection(
          title: 'Customer rating',
          children: [
            for (final double rating in kRatingOptions)
              _chip(
                key: ValueKey<String>('filter-rating-${rating.toInt()}'),
                label: ratingFilterLabel(rating),
                selected: query.minRating == rating,
                onTap: () {
                  final bool active = query.minRating == rating;
                  onChanged(query.copyWith(minRating: active ? null : rating));
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _FilterSection(
          title: 'Deals & availability',
          children: [
            _chip(
              key: const ValueKey<String>('filter-on-sale'),
              label: 'On sale',
              selected: query.onSaleOnly,
              onTap: () =>
                  onChanged(query.copyWith(onSaleOnly: !query.onSaleOnly)),
            ),
            _chip(
              key: const ValueKey<String>('filter-in-stock'),
              label: 'In stock',
              selected: query.inStockOnly,
              onTap: () =>
                  onChanged(query.copyWith(inStockOnly: !query.inStockOnly)),
            ),
          ],
        ),
      ],
    );

    if (embedded) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: content,
    );
  }

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      key: key,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: true,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelStyle: AppTypography.caption.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accentSoft,
      checkmarkColor: AppColors.accentText,
      side: BorderSide(
        color: selected ? AppColors.accentOrange : AppColors.border,
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: children,
        ),
      ],
    );
  }
}
