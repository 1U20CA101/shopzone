import 'package:material_ui/material_ui.dart';

/// Shared motion durations so every animation in ShopZone feels consistent.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration pageTransition = Duration(milliseconds: 320);
  static const Duration stagger = Duration(milliseconds: 70);
}

/// Shared easing curves used by navigation, reveals and micro-interactions.
abstract final class AppCurves {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutQuart;
  static const Curve entrance = Curves.easeOutCubic;
  static const Curve carousel = Curves.easeInOutCubic;
}
