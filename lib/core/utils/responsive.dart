import 'package:material_ui/material_ui.dart';

/// Width bands used to adapt layouts across phones, tablets and desktops.
enum ScreenSize {
  /// Phones: below 600 logical pixels.
  mobile,

  /// Small tablets and large phones: 600–1023 logical pixels.
  tablet,

  /// Laptops: 1024–1439 logical pixels.
  laptop,

  /// Large desktops: 1440 logical pixels and above.
  desktop,
}

/// Breakpoint thresholds (in logical pixels) backing [Responsive].
abstract final class Breakpoints {
  static const double tabletMin = 600;
  static const double laptopMin = 1024;
  static const double desktopMin = 1440;
}

/// Responsive helpers built on [MediaQuery] width.
abstract final class Responsive {
  /// The active [ScreenSize] for the current viewport width.
  static ScreenSize sizeOf(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  /// Classifies an arbitrary [width] into a [ScreenSize].
  static ScreenSize fromWidth(double width) {
    if (width < Breakpoints.tabletMin) return ScreenSize.mobile;
    if (width < Breakpoints.laptopMin) return ScreenSize.tablet;
    if (width < Breakpoints.desktopMin) return ScreenSize.laptop;
    return ScreenSize.desktop;
  }

  static bool isMobile(BuildContext context) =>
      sizeOf(context) == ScreenSize.mobile;

  static bool isTablet(BuildContext context) =>
      sizeOf(context) == ScreenSize.tablet;

  static bool isLaptop(BuildContext context) =>
      sizeOf(context) == ScreenSize.laptop;

  static bool isDesktop(BuildContext context) =>
      sizeOf(context) == ScreenSize.desktop;

  /// Picks a value for the active breakpoint, falling back to the nearest
  /// smaller breakpoint when a larger one is not supplied.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? laptop,
    T? desktop,
  }) {
    return switch (sizeOf(context)) {
      ScreenSize.mobile => mobile,
      ScreenSize.tablet => tablet ?? mobile,
      ScreenSize.laptop => laptop ?? tablet ?? mobile,
      ScreenSize.desktop => desktop ?? laptop ?? tablet ?? mobile,
    };
  }
}
