import 'package:material_ui/material_ui.dart';

/// Spacing scale (logical pixels) used for padding, gaps and section rhythm.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double section = 40;
  static const double huge = 48;
}

/// Corner radii. ShopZone keeps cards crisp (8px) rather than pill-shaped.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Subtle elevation presets shared by cards, sticky bars and popovers.
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F0F1111), blurRadius: 10, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x240F1111), blurRadius: 22, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> bar = [
    BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 4)),
  ];
}
