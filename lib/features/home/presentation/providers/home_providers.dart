import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/models/product_query.dart';

/// Top discounted products for the home deal spotlight and Today's Deals row.
const ProductQuery kHomeDealsQuery = ProductQuery(
  onSaleOnly: true,
  sort: ProductSort.biggestDiscount,
  pageSize: 6,
);

/// Best selling products shown on the home page.
const ProductQuery kHomeBestSellersQuery = ProductQuery(
  sort: ProductSort.bestSelling,
  pageSize: 10,
);

/// Newest products shown on the home page.
const ProductQuery kHomeNewArrivalsQuery = ProductQuery(
  sort: ProductSort.newest,
  pageSize: 10,
);

/// Whether promotional secondary sections on the home page are visible.
///
/// Kept as a provider so tests and previews can hide optional sections without
/// altering the page implementation.
final homePromoEnabledProvider = Provider<bool>((Ref ref) => true);
