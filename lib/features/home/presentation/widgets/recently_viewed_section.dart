import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/product_collection.dart';

/// Home section that resurfaces recently viewed products.
///
/// Hidden entirely until the shopper has opened at least one product, and
/// always resolves products against the live catalog.
class RecentlyViewedSection extends ConsumerWidget {
  const RecentlyViewedSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<String> ids = ref.watch(recentlyViewedControllerProvider);
    if (ids.isEmpty) return const SizedBox.shrink();

    final AsyncValue<List<Product>> products = ref.watch(
      recentlyViewedProductsProvider,
    );
    return products.when(
      data: (List<Product> items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: 'Recently viewed',
              subtitle: 'Pick up where you left off.',
              actionLabel: 'Clear history',
              actionIcon: Icons.delete_outline_rounded,
              onAction: () =>
                  ref.read(recentlyViewedControllerProvider.notifier).clear(),
            ),
            const SizedBox(height: AppSpacing.lg),
            ProductCollection(products: items),
          ],
        );
      },
      loading: () => const SizedBox(height: 120),
      error: (Object error, StackTrace _) => const SizedBox.shrink(),
    );
  }
}
