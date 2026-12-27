/// Route paths and names for every planned ShopZone screen.
///
/// Only routes that are actually built are registered in `app_router.dart`;
/// later phases attach their pages to these existing constants.
abstract final class AppRoutes {
  static const String home = '/';
  static const String products = '/products';
  static const String productDetailsPattern = '/products/:productId';
  static const String search = '/search';
  static const String categories = '/categories';
  static const String categoryPattern = '/category/:categoryId';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String orderDetailsPattern = '/orders/:orderId';
  static const String orderTrackingPattern = '/orders/:orderId/track';
  static const String account = '/account';
  static const String editProfile = '/account/profile';
  static const String addresses = '/account/addresses';
  static const String deals = '/deals';
  static const String bestSellers = '/best-sellers';
  static const String newArrivals = '/new-arrivals';
  static const String about = '/about';
  static const String contact = '/contact';
  static const String privacyPolicy = '/privacy-policy';
  static const String terms = '/terms';

  /// Builds the product details path for [productId].
  static String productDetails(String productId) => '/products/$productId';

  /// Builds the search results location for an optional [query] and
  /// [categoryId]. Empty values are omitted so `/search` stays clean.
  static String searchResults({String? query, String? categoryId}) {
    final String trimmed = query?.trim() ?? '';
    final Map<String, String> parameters = <String, String>{
      if (trimmed.isNotEmpty) 'q': trimmed,
      if (categoryId != null && categoryId.isNotEmpty) 'category': categoryId,
    };
    return Uri(
      path: search,
      queryParameters: parameters.isEmpty ? null : parameters,
    ).toString();
  }

  /// Builds the category listing path for [categoryId].
  static String category(String categoryId) => '/category/$categoryId';

  /// Builds the order details path for [orderId].
  static String orderDetails(String orderId) => '/orders/$orderId';

  /// Builds the order tracking path for [orderId].
  static String orderTracking(String orderId) => '/orders/$orderId/track';
}

/// Named route identifiers for `context.goNamed` / `context.pushNamed`.
abstract final class RouteNames {
  static const String home = 'home';
  static const String products = 'products';
  static const String productDetails = 'product-details';
  static const String search = 'search';
  static const String categories = 'categories';
  static const String category = 'category';
  static const String cart = 'cart';
  static const String wishlist = 'wishlist';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgot-password';
  static const String checkout = 'checkout';
  static const String orders = 'orders';
  static const String orderDetails = 'order-details';
  static const String orderTracking = 'order-tracking';
  static const String account = 'account';
  static const String editProfile = 'edit-profile';
  static const String addresses = 'addresses';
  static const String deals = 'deals';
  static const String bestSellers = 'best-sellers';
  static const String newArrivals = 'new-arrivals';
  static const String about = 'about';
  static const String contact = 'contact';
  static const String privacyPolicy = 'privacy-policy';
  static const String terms = 'terms';
}
