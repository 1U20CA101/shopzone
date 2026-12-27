import '../../../../app/router/app_routes.dart';

/// A single link shown in the storefront footer.
class FooterLink {
  const FooterLink(this.label, this.path);

  /// Visible link text.
  final String label;

  /// In-app route opened when the link is activated.
  final String path;
}

/// A titled group of footer links.
class FooterSection {
  const FooterSection({required this.title, required this.links});

  /// Group heading, e.g. `Shop`.
  final String title;

  /// Links listed under the heading.
  final List<FooterLink> links;
}

/// Footer link groups. Every path points at a registered route so no footer
/// link can ever dead-end.
const List<FooterSection> kFooterSections = <FooterSection>[
  FooterSection(
    title: 'Shop',
    links: <FooterLink>[
      FooterLink('Deals', AppRoutes.deals),
      FooterLink('Best Sellers', AppRoutes.bestSellers),
      FooterLink('New Arrivals', AppRoutes.newArrivals),
      FooterLink('All Categories', AppRoutes.categories),
      FooterLink('Wishlist', AppRoutes.wishlist),
    ],
  ),
  FooterSection(
    title: 'Your Account',
    links: <FooterLink>[
      FooterLink('Sign in', AppRoutes.login),
      FooterLink('Your Account', AppRoutes.account),
      FooterLink('Your Orders', AppRoutes.orders),
      FooterLink('Your Cart', AppRoutes.cart),
    ],
  ),
  FooterSection(
    title: 'Help & Support',
    links: <FooterLink>[
      FooterLink('About ShopZone', AppRoutes.about),
      FooterLink('Contact Us', AppRoutes.contact),
      FooterLink('Privacy Policy', AppRoutes.privacyPolicy),
      FooterLink('Terms of Use', AppRoutes.terms),
    ],
  ),
];
