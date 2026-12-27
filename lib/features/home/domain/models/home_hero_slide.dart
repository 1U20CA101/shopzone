import 'package:material_ui/material_ui.dart';

/// A single promotional slide shown in the storefront home hero carousel.
///
/// Slides are curated content: each one promotes a real destination inside the
/// app (a collection, department or deal page) so every call to action leads
/// somewhere useful.
class HomeHeroSlide {
  const HomeHeroSlide({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.primaryRoute,
    required this.imageUrl,
    required this.gradient,
    this.secondaryLabel,
    this.secondaryRoute,
    this.badge,
  });

  /// Stable identifier used for keys and semantics.
  final String id;

  /// Small uppercase kicker above the headline.
  final String eyebrow;

  /// Headline shown in large type; may contain a line break.
  final String title;

  /// Supporting sentence under the headline.
  final String subtitle;

  /// Primary call-to-action label.
  final String primaryLabel;

  /// In-app route opened by the primary call to action.
  final String primaryRoute;

  /// Optional secondary call-to-action label.
  final String? secondaryLabel;

  /// In-app route opened by the secondary call to action.
  final String? secondaryRoute;

  /// Background lifestyle photo.
  final String imageUrl;

  /// Brand gradient painted behind and over the photo.
  final List<Color> gradient;

  /// Optional small pill badge, e.g. `Up to 40% off`.
  final String? badge;
}
