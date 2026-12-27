import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../../shared/widgets/discount_badge.dart';
import '../../../../shared/widgets/price_tag.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../catalog/domain/models/product.dart';
import '../../../catalog/domain/models/product_query.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/product_card.dart';
import '../../../catalog/presentation/widgets/product_image.dart';
import '../providers/home_providers.dart';

/// Dark promotional banner that spotlights the single biggest discount in the
/// catalog. Tapping the CTA opens that product's details page.
class DealSpotlight extends ConsumerWidget {
  const DealSpotlight({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ProductPage> page = ref.watch(
      productQueryProvider(kHomeDealsQuery),
    );

    return page.when(
      data: (ProductPage result) {
        if (result.items.isEmpty) return const SizedBox.shrink();
        return _SpotlightCard(product: result.items.first);
      },
      loading: () => const _SpotlightSkeleton(),
      error: (Object error, StackTrace _) => const SizedBox.shrink(),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.product});

  final Product product;

  static const LinearGradient _background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF131921), Color(0xFF26364A), Color(0xFF3E2E1B)],
    stops: <double>[0, 0.58, 1],
  );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 820;
        final Widget copy = _copy(context, textTheme);
        final Widget image = _image(context);
        final Widget content = wide
            ? Row(
                children: [
                  Expanded(flex: 6, child: copy),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(flex: 4, child: image),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 190,
                    child: ClipRRect(
                      borderRadius: AppRadius.mdAll,
                      child: image,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  copy,
                ],
              );

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: _background,
            borderRadius: AppRadius.lgAll,
            boxShadow: AppShadows.raised,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: Stack(
              children: [
                Positioned(
                  right: -70,
                  top: -90,
                  child: IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentOrange.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(
                    wide ? AppSpacing.xxl : AppSpacing.xl,
                  ),
                  child: content,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _copy(BuildContext context, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            const DiscountBadge(
              label: 'DEAL OF THE DAY',
              backgroundColor: AppColors.accentOrange,
              foregroundColor: AppColors.textPrimary,
            ),
            DiscountBadge(label: '-${product.discountPercent}% today'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            height: 1.25,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            RatingStars(
              rating: product.rating,
              size: 17,
              showValue: true,
              onDark: true,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${AppFormatters.compactCount(product.reviewCount)} ratings',
              style: AppTypography.caption.copyWith(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PriceTag(
          price: product.price,
          originalPrice: product.listPrice,
          size: PriceTagSize.large,
          showSavings: true,
          onDark: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        ShopZoneButton(
          label: 'Claim this deal',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => context.push(AppRoutes.productDetails(product.id)),
        ),
      ],
    );
  }

  Widget _image(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: AppRadius.mdAll,
            ),
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: ProductImage(
                url: product.imageUrl,
                seed: product.id,
                icon: iconForCategory(product.categoryId),
                semanticLabel: product.title,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightSkeleton extends StatelessWidget {
  const _SpotlightSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        color: AppColors.secondaryNavy,
        borderRadius: AppRadius.lgAll,
      ),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ShimmerBox(width: 140, height: 20),
          SizedBox(height: 18),
          ShimmerBox(width: 360, height: 26),
          SizedBox(height: 12),
          ShimmerBox(width: 260, height: 26),
          SizedBox(height: 22),
          ShimmerBox(width: 180, height: 32),
          SizedBox(height: 22),
          ShimmerBox(width: 160, height: 44),
        ],
      ),
    );
  }
}
