import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../navigation/domain/models/nav_department.dart';
import '../../../navigation/presentation/providers/navigation_providers.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../providers/recent_searches_provider.dart';

/// Phase 2 preview of the search destination.
///
/// Confirms that the header search bar, URL query parameters and persisted
/// recent-search history work end to end. Phase 4 replaces this screen with
/// real product results, filters and sorting.
class SearchPreviewPage extends ConsumerWidget {
  const SearchPreviewPage({super.key, this.query, this.categoryId});

  /// Search text from the `q` query parameter.
  final String? query;

  /// Department id from the `category` query parameter.
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String cleanedQuery = query?.trim() ?? '';
    final List<String> recent = ref.watch(recentSearchesProvider);
    final List<NavDepartment> departments = ref.watch(navDepartmentsProvider);

    NavDepartment? department;
    for (final NavDepartment candidate in departments) {
      if (candidate.id == categoryId) department = candidate;
    }

    return StorefrontLayout(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
        child: ContentContainer(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    cleanedQuery.isEmpty
                        ? 'SEARCH · PHASE 4 PREVIEW'
                        : 'SEARCH RESULTS · PHASE 4 PREVIEW',
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    cleanedQuery.isEmpty
                        ? 'Search ShopZone'
                        : 'Results for “$cleanedQuery”',
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _subtitle(cleanedQuery, department),
                    style: AppTypography.bodySecondary.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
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
                            Icons.storefront_outlined,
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
                                'Product results arrive in Phase 4',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'This preview confirms the search bar, URL and '
                                'recent-search history are wired up. The '
                                'catalog, filters and sorting are built in '
                                'Phase 4.',
                                style: AppTypography.bodySecondary.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent searches',
                          style: textTheme.titleLarge,
                        ),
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
                              'No recent searches yet. Submit a search from '
                              'the bar above and it will be saved here on '
                              'this device.',
                              style: AppTypography.caption.copyWith(
                                fontSize: 13,
                              ),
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
                            onPressed: () => context.go(
                              AppRoutes.searchResults(query: term),
                            ),
                            onDeleted: () => ref
                                .read(recentSearchesProvider.notifier)
                                .remove(term),
                            deleteButtonTooltipMessage: 'Remove $term',
                            tooltip: 'Search again for $term',
                          ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      ShopZoneButton(
                        label: 'Back to ShopZone',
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

  String _subtitle(String cleanedQuery, NavDepartment? department) {
    if (cleanedQuery.isEmpty) {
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
