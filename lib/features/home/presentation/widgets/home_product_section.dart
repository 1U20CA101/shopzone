import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/failure.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/domain/models/product_query.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/product_collection.dart';

/// Data-driven product section used on the home page (Today's Deals, Best
/// Sellers, New Arrivals).
///
/// Pulls a single page from [productQueryProvider] so the section always shows
/// the same results as the matching collection page.
class HomeProductSection extends ConsumerWidget {
  const HomeProductSection({
    super.key,
    required this.title,
    required this.query,
    required this.actionLabel,
    required this.actionRoute,
    this.subtitle,
    this.excludeFirst = false,
    this.maxItems,
    this.skeletonCount = 5,
  });

  /// Section heading.
  final String title;

  /// Optional supporting line under the heading.
  final String? subtitle;

  /// Query sent to the catalog repository.
  final ProductQuery query;

  /// Label for the trailing "see all" link.
  final String actionLabel;

  /// Route opened by the trailing link.
  final String actionRoute;

  /// Skips the first product (used when the top deal is already spotlighted).
  final bool excludeFirst;

  /// Caps how many products are displayed from the fetched page.
  final int? maxItems;

  /// Number of skeleton cards shown while loading.
  final int skeletonCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ProductPage> page = ref.watch(productQueryProvider(query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          subtitle: subtitle,
          actionLabel: actionLabel,
          onAction: () => context.go(actionRoute),
        ),
        const SizedBox(height: AppSpacing.lg),
        page.when(
          data: (ProductPage result) {
            List<Product> items = result.items;
            if (excludeFirst && items.isNotEmpty) {
              items = items.skip(1).toList(growable: false);
            }
            if (maxItems != null && items.length > maxItems!) {
              items = items.take(maxItems!).toList(growable: false);
            }
            if (items.isEmpty) {
              return Text(
                'Nothing to show here right now. Check back soon.',
                style: AppTypography.bodySecondary,
              );
            }
            return ProductCollection(products: items);
          },
          loading: () => ProductCollectionSkeleton(itemCount: skeletonCount),
          error: (Object error, StackTrace _) => ErrorStateView(
            title: 'We could not load these products',
            message: error is Failure ? error.message : null,
            compact: true,
            onRetry: () => ref.invalidate(productQueryProvider(query)),
          ),
        ),
      ],
    );
  }
}
