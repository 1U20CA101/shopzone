import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import 'header_action.dart';

/// Header cart action with a live item-count badge.
///
/// The count comes from the persisted cart through [cartItemCountProvider],
/// so the badge updates the moment a product is added anywhere in the store.
class CartAction extends ConsumerWidget {
  const CartAction({super.key, required this.onPressed, this.showLabel = true});

  /// Opens the cart.
  final VoidCallback onPressed;

  /// Whether the word "Cart" is shown next to the icon.
  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = ref.watch(cartItemCountProvider);
    final String countLabel = count == 1 ? '1 item' : '$count items';
    final String semantic = 'Cart, $countLabel';

    final Widget icon = count > 0
        ? SizedBox(
            width: 44,
            height: 34,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  left: 0,
                  top: 4,
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
                Positioned(top: 0, right: 0, child: _CartBadge(count: count)),
              ],
            ),
          )
        : const SizedBox(
            width: 30,
            height: 34,
            child: Center(
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 28,
                color: Colors.white,
              ),
            ),
          );

    return HeaderNavButton(
      onTap: onPressed,
      leading: icon,
      title: showLabel ? 'Cart' : null,
      tooltip: showLabel ? null : semantic,
      semanticLabel: semantic,
    );
  }
}

class _CartBadge extends StatelessWidget {
  const _CartBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.accentOrange,
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppTypography.inter(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.0,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
