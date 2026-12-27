/// SharedPreferences keys reserved for persisted application data.
///
/// Feature repositories own reading and writing these keys through
/// `StorageService`; UI widgets never touch storage directly.
abstract final class StorageKeys {
  static const String cartItems = 'shopzone.cart.items';
  static const String wishlistItems = 'shopzone.wishlist.items';
  static const String recentlyViewed = 'shopzone.recently_viewed';
  static const String recentSearches = 'shopzone.recent_searches';
  static const String themeMode = 'shopzone.settings.theme_mode';
  static const String authSession = 'shopzone.auth.session';
  static const String deliveryLocation = 'shopzone.user.delivery_location';
  static const String savedAddresses = 'shopzone.user.addresses';
  static const String orders = 'shopzone.orders';
}
