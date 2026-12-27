import 'package:material_ui/material_ui.dart';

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
