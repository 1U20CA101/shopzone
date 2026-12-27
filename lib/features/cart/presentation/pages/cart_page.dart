import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../catalog/presentation/widgets/catalog_header.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../../../wishlist/presentation/providers/wishlist_providers.dart';
import '../../domain/models/cart_summary.dart';
import '../providers/cart_providers.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary_card.dart';

/// Shopping cart page at `/cart`.
///
/// Lists every cart line with quantity controls, delete with undo and "Save
/// for later", beside an order summary that tracks free-delivery progress and
/// leads to checkout. Shows a friendly empty state when the cart has no items.
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CartEntry>> entriesAsync = ref.watch(
      cartEntriesProvider,
    );
    final CartSummary summary = ref.watch(cartSummaryProvider);
    final int wishlistCount = ref.watch(wishlistCountProvider);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final bool hasData = entriesAsync.hasValue;
    final List<CartEntry> entries = entriesAsync.value ?? const <CartEntry>[];
    final bool showError = entriesAsync.hasError && !hasData;

    final Widget body;
    String stateKey;
    if (showError) {
      stateKey = 'cart-error';
      final Object? error = entriesAsync.error;
      body = ErrorStateView(
        title: 'We could not load your cart',
        message: error is Failure ? error.message : null,
        onRetry: () => ref.invalidate(cartEntriesProvider),
      );
    } else if (!hasData) {
      stateKey = 'cart-loading';
      body = const _CartLoading();
    } else if (entries.isEmpty) {
      stateKey = 'cart-empty';
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: EmptyStateView(
            icon: Icons.shopping_cart_outlined,
            title: 'Your ShopZone cart is empty',
            message:
                "Explore today's deals and add something you love. Items in "
                'your cart stay saved on this device.',
            actionLabel: 'Start shopping',
            onAction: () => context.go(AppRoutes.products),
            secondaryActionLabel: wishlistCount > 0
                ? 'View wishlist ($wishlistCount)'
                : 'View wishlist',
            onSecondaryAction: () => context.go(AppRoutes.wishlist),
          ),
        ),
      );
    } else {
      stateKey = 'cart-${entries.map((CartEntry e) => e.product.id).join('|')}';
      body = _CartContent(entries: entries, summary: summary);
    }

    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CatalogHeader(
            title: 'Shopping Cart',
            eyebrow: 'Your bag',
            description:
                'Review your items, update quantities and check out when you '
                'are ready.',
            icon: Icons.shopping_cart_outlined,
            breadcrumbLabel: 'Cart',
            total: entries.isNotEmpty ? entries.length : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          ContentContainer(
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : AppDurations.medium,
              switchInCurve: AppCurves.standard,
              switchOutCurve: AppCurves.standard,
              child: KeyedSubtree(key: ValueKey<String>(stateKey), child: body),
            ),
          ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }
}

class _CartContent extends StatelessWidget {
  const _CartContent({required this.entries, required this.summary});

  final List<CartEntry> entries;
  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Widget items = _CartItemsPanel(
      entries: entries,
      itemCount: summary.itemCount,
      reduceMotion: reduceMotion,
    );
    final Widget summaryCard = CartSummaryCard(summary: summary);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 1024) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: items),
              const SizedBox(width: AppSpacing.xxl),
              SizedBox(width: 340, child: summaryCard),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            items,
            const SizedBox(height: AppSpacing.xl),
            summaryCard,
          ],
        );
      },
    );
  }
}

class _CartItemsPanel extends ConsumerWidget {
  const _CartItemsPanel({
    required this.entries,
    required this.itemCount,
    required this.reduceMotion,
  });

  final List<CartEntry> entries;
  final int itemCount;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Duration duration = reduceMotion
        ? Duration.zero
        : AppDurations.medium;
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < entries.length; i++) {
      if (i > 0) children.add(const Divider(height: 1));
      final CartEntry entry = entries[i];
      children.add(
        CartItemTile(
          key: ValueKey<String>('cart-row-${entry.product.id}'),
          entry: entry,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: duration,
        curve: AppCurves.standard,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: duration,
          switchInCurve: AppCurves.standard,
          switchOutCurve: AppCurves.standard,
          child: Column(
            key: ValueKey<String>(
              entries.map((CartEntry e) => e.product.id).join('|'),
            ),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Text(
                        '$itemCount ${itemCount == 1 ? 'item' : 'items'} in '
                        'your cart',
                        style: AppTypography.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey<String>('cart-clear'),
                      onPressed: () => _confirmClearCart(context, ref),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.link,
                        textStyle: AppTypography.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 36),
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('Clear cart'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks the shopper to confirm before removing every line from the cart.
Future<void> _confirmClearCart(BuildContext context, WidgetRef ref) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Clear your cart?'),
        content: const Text(
          'This removes every item from your cart. Products saved on your '
          'wishlist are not affected.',
        ),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('cart-clear-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey<String>('cart-clear-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear cart'),
          ),
        ],
      );
    },
  );
  if (confirmed != true) return;

  ref.read(cartControllerProvider.notifier).clear();
  if (!context.mounted) return;
  showAppSnackBar(context, 'Cart cleared');
}

class _CartLoading extends StatelessWidget {
  const _CartLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('cart-loading-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < 2; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerBox(
                  width: 88,
                  height: 88,
                  borderRadius: AppRadius.mdAll,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ShimmerBox(width: 72, height: 10),
                      SizedBox(height: 10),
                      ShimmerBox(height: 14),
                      SizedBox(height: 6),
                      ShimmerBox(width: 150, height: 14),
                      SizedBox(height: 14),
                      ShimmerBox(
                        width: 120,
                        height: 36,
                        borderRadius: AppRadius.mdAll,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
