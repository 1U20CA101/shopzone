import 'package:material_ui/material_ui.dart';

import '../../features/navigation/domain/models/nav_department.dart';
import 'app_routes.dart';

/// Describes a section that is linked from the storefront chrome but is
/// implemented in a later phase.
///
/// Preview screens keep every navigation link functional today and are
/// replaced route by route as each phase lands.
class SectionPreviewSpec {
  const SectionPreviewSpec({
    required this.name,
    required this.path,
    required this.title,
    required this.eyebrow,
    required this.description,
    required this.phase,
    required this.icon,
    required this.highlights,
  });

  /// Route name from [RouteNames].
  final String name;

  /// Route path from [AppRoutes].
  final String path;

  /// Page heading.
  final String title;

  /// Small uppercase kicker above the heading.
  final String eyebrow;

  /// Short explanation of what this section will contain.
  final String description;

  /// Phase in which the real screen is built.
  final String phase;

  /// Icon representing the section.
  final IconData icon;

  /// Bullet list of what the finished section will offer.
  final List<String> highlights;
}

/// Previews for routes that are linked from the header, drawer or footer but
/// not implemented yet.
const List<SectionPreviewSpec> kSectionPreviews = <SectionPreviewSpec>[
  SectionPreviewSpec(
    name: RouteNames.deals,
    path: AppRoutes.deals,
    title: 'Deals',
    eyebrow: 'SECTION PREVIEW · PHASE 4',
    phase: 'Phase 4',
    icon: Icons.local_offer_outlined,
    description:
        "Today's deals, limited-time offers and clearance picks will be listed "
        'here once the product catalog and listing pages arrive.',
    highlights: <String>[
      'Discounted products with savings badges',
      'Filter deals by department and price',
      'Sort by discount, price or popularity',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.bestSellers,
    path: AppRoutes.bestSellers,
    title: 'Best Sellers',
    eyebrow: 'SECTION PREVIEW · PHASE 4',
    phase: 'Phase 4',
    icon: Icons.trending_up_rounded,
    description:
        'The most-loved products across ShopZone will be ranked here, with '
        'ratings, review counts and quick add-to-cart actions.',
    highlights: <String>[
      'Top-ranked products by department',
      'Ratings and review counts at a glance',
      'Quick add to cart from the grid',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.newArrivals,
    path: AppRoutes.newArrivals,
    title: 'New Arrivals',
    eyebrow: 'SECTION PREVIEW · PHASE 4',
    phase: 'Phase 4',
    icon: Icons.auto_awesome_outlined,
    description:
        'Fresh products land here first once the catalog is live, grouped so '
        'you can see what just arrived across every department.',
    highlights: <String>[
      'Recently added products across departments',
      'Department filters and sorting',
      'Product cards with prices and ratings',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.categories,
    path: AppRoutes.categories,
    title: 'All Categories',
    eyebrow: 'SECTION PREVIEW · PHASE 3',
    phase: 'Phase 3',
    icon: Icons.grid_view_outlined,
    description:
        'The full department directory arrives with the home catalog in '
        'Phase 3, complete with category tiles, featured brands and top picks.',
    highlights: <String>[
      'Ten departments in one directory',
      'Featured products inside each department',
      'Links into every category listing',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.cart,
    path: AppRoutes.cart,
    title: 'Your Cart',
    eyebrow: 'SECTION PREVIEW · PHASE 5',
    phase: 'Phase 5',
    icon: Icons.shopping_cart_outlined,
    description:
        'Cart items, quantity controls, saved-for-later and order totals will '
        'live here. The header cart badge is already wired to the cart count.',
    highlights: <String>[
      'Add, update and remove cart items',
      'Order summary with delivery estimate',
      'Saved for later, kept across visits',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.wishlist,
    path: AppRoutes.wishlist,
    title: 'Your Wishlist',
    eyebrow: 'SECTION PREVIEW · PHASE 5',
    phase: 'Phase 5',
    icon: Icons.favorite_border_rounded,
    description:
        'Tap the heart on any product to save it for later. The wishlist page '
        'and its persistence arrive in Phase 5.',
    highlights: <String>[
      'Saved products with price and rating',
      'Move items straight to the cart',
      'Stored locally between visits',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.login,
    path: AppRoutes.login,
    title: 'Sign in',
    eyebrow: 'SECTION PREVIEW · PHASE 6',
    phase: 'Phase 6',
    icon: Icons.login_rounded,
    description:
        'Account sign-in arrives in Phase 6 with registration, password help '
        'and a session that is remembered on this device.',
    highlights: <String>[
      'Email and password sign-in with validation',
      'Create a ShopZone account in seconds',
      'Remembered session on this device',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.account,
    path: AppRoutes.account,
    title: 'Your Account',
    eyebrow: 'SECTION PREVIEW · PHASE 6',
    phase: 'Phase 6',
    icon: Icons.person_outline_rounded,
    description:
        'Profile details, saved addresses and account settings arrive in '
        'Phase 6.',
    highlights: <String>[
      'Edit your name, email and phone',
      'Manage saved delivery addresses',
      'Shortcuts to orders and wishlist',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.orders,
    path: AppRoutes.orders,
    title: 'Your Orders',
    eyebrow: 'SECTION PREVIEW · PHASE 7',
    phase: 'Phase 7',
    icon: Icons.receipt_long_outlined,
    description:
        'Order history, invoices and live tracking arrive with checkout in '
        'Phase 7.',
    highlights: <String>[
      'Every order with status and totals',
      'Track shipments step by step',
      'Reorder favourite items',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.about,
    path: AppRoutes.about,
    title: 'About ShopZone',
    eyebrow: 'SECTION PREVIEW · PHASE 8',
    phase: 'Phase 8',
    icon: Icons.info_outline_rounded,
    description:
        'The ShopZone story, what we stand for and how the storefront works. '
        'This informational page is filled in during the final polish phase.',
    highlights: <String>[
      'Our mission and shopping promise',
      'How delivery and support work',
      'Ways to reach the team',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.contact,
    path: AppRoutes.contact,
    title: 'Contact Us',
    eyebrow: 'SECTION PREVIEW · PHASE 8',
    phase: 'Phase 8',
    icon: Icons.support_agent_outlined,
    description:
        'Customer support options, response times and a contact form arrive in '
        'the final phase.',
    highlights: <String>[
      'Email and chat support details',
      'Common questions answered',
      'Send a message to the support team',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.privacyPolicy,
    path: AppRoutes.privacyPolicy,
    title: 'Privacy Policy',
    eyebrow: 'SECTION PREVIEW · PHASE 8',
    phase: 'Phase 8',
    icon: Icons.privacy_tip_outlined,
    description:
        'The full privacy policy is being prepared for the final phase. '
        'ShopZone stores only what it needs on this device to remember your '
        'cart, wishlist and preferences.',
    highlights: <String>[
      'What is stored on your device',
      'How account data is protected',
      'How to request data removal',
    ],
  ),
  SectionPreviewSpec(
    name: RouteNames.terms,
    path: AppRoutes.terms,
    title: 'Terms of Use',
    eyebrow: 'SECTION PREVIEW · PHASE 8',
    phase: 'Phase 8',
    icon: Icons.description_outlined,
    description:
        'Terms of use for shopping with ShopZone will be published in the '
        'final phase.',
    highlights: <String>[
      'Orders, pricing and payment terms',
      'Delivery and returns summary',
      'Account responsibilities',
    ],
  ),
];

/// Builds the preview shown for `/category/<categoryId>`.
SectionPreviewSpec departmentPreview(String categoryId) {
  final NavDepartment? department = navDepartmentById(categoryId);
  final String label = department?.label ?? 'Department';
  return SectionPreviewSpec(
    name: RouteNames.category,
    path: AppRoutes.category(categoryId),
    title: label,
    eyebrow: 'DEPARTMENT PREVIEW · PHASE 4',
    phase: 'Phase 4',
    icon: department?.icon ?? Icons.category_outlined,
    description:
        'The $label listing arrives in Phase 4 with product grids, filters, '
        'sorting and product details. Try the search bar above in the '
        'meantime.',
    highlights: <String>[
      'Product cards with prices and ratings',
      'Filters for price, brand and rating',
      'Sorting and pagination',
    ],
  );
}
