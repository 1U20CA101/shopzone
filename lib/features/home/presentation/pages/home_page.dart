import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/animations/fade_slide_in.dart';
import '../../../../shared/widgets/content_container.dart';
import '../../../navigation/presentation/widgets/storefront_layout.dart';
import '../providers/home_providers.dart';
import '../widgets/deal_spotlight.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/home_category_section.dart';
import '../widgets/home_perks.dart';
import '../widgets/home_product_section.dart';
import '../widgets/recently_viewed_section.dart';
import '../../data/home_hero_slides.dart';

/// The ShopZone storefront home page.
///
/// Composes the promotional hero carousel, service promises, department grid,
/// deal spotlight, Today's Deals, Best Sellers, editorial promo cards, New
/// Arrivals and the shopper's recently viewed products. Every section reads
/// from the catalog repository through Riverpod providers, so the same layout
/// serves mock data today and the REST backend later without changes.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool promosEnabled = ref.watch(homePromoEnabledProvider);

    return StorefrontLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xl),
          const FadeSlideIn(
            child: ContentContainer(
              child: HeroCarousel(slides: kHomeHeroSlides),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const FadeSlideIn(
            delay: Duration(milliseconds: 60),
            child: ContentContainer(child: HomePerkStrip()),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          const FadeSlideIn(
            delay: Duration(milliseconds: 80),
            child: ContentContainer(child: HomeCategorySection()),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          const FadeSlideIn(
            delay: Duration(milliseconds: 100),
            child: ContentContainer(child: DealSpotlight()),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          const FadeSlideIn(
            delay: Duration(milliseconds: 120),
            child: ContentContainer(
              child: HomeProductSection(
                title: "Today's Deals",
                subtitle: 'Limited-time prices on shopper favourites.',
                query: kHomeDealsQuery,
                actionLabel: 'See all deals',
                actionRoute: AppRoutes.deals,
                excludeFirst: true,
                maxItems: 5,
                skeletonCount: 5,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          const FadeSlideIn(
            delay: Duration(milliseconds: 140),
            child: ContentContainer(
              child: HomeProductSection(
                title: 'Best Sellers',
                subtitle: 'What shoppers are buying and loving this week.',
                query: kHomeBestSellersQuery,
                actionLabel: 'See best sellers',
                actionRoute: AppRoutes.bestSellers,
                maxItems: 10,
                skeletonCount: 5,
              ),
            ),
          ),
          if (promosEnabled) ...<Widget>[
            const SizedBox(height: AppSpacing.section),
            const FadeSlideIn(
              delay: Duration(milliseconds: 150),
              child: ContentContainer(child: HomePromoBand()),
            ),
          ],
          const SizedBox(height: AppSpacing.section),
          const FadeSlideIn(
            delay: Duration(milliseconds: 160),
            child: ContentContainer(
              child: HomeProductSection(
                title: 'New Arrivals',
                subtitle: 'Fresh products that just landed on ShopZone.',
                query: kHomeNewArrivalsQuery,
                actionLabel: 'See new arrivals',
                actionRoute: AppRoutes.newArrivals,
                maxItems: 10,
                skeletonCount: 5,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          const FadeSlideIn(
            delay: Duration(milliseconds: 180),
            child: ContentContainer(child: RecentlyViewedSection()),
          ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }
}
