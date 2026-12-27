import 'package:material_ui/material_ui.dart';

/// ShopZone brand palette.
///
/// The palette is intentionally practical and shopping-focused: deep navy
/// navigation bars, a warm orange accent for calls to action and a soft grey
/// page background that lets white product cards stand out.
abstract final class AppColors {
  /// Top navigation bar background.
  static const Color primaryNavy = Color(0xFF131921);

  /// Secondary navigation bar / sub-header background.
  static const Color secondaryNavy = Color(0xFF232F3E);

  /// Highlighted hover band that sits above the footer ("Back to top").
  static const Color footerBand = Color(0xFF37475A);

  /// Darkest band at the very bottom of the footer.
  static const Color footerBottom = Color(0xFF131A22);

  /// Primary brand accent (search button, focus rings, highlights).
  static const Color accentOrange = Color(0xFFFF9900);

  /// Secondary accent (main call-to-action buttons such as Add to cart).
  static const Color accentYellow = Color(0xFFFFD814);

  /// Darker orange that keeps accessible contrast when used as text on white.
  static const Color accentText = Color(0xFFC45500);

  /// Page background behind cards and sections.
  static const Color pageBackground = Color(0xFFEAEDED);

  /// Card and surface background.
  static const Color surface = Color(0xFFFFFFFF);

  /// Subtle alternate surface for zebra rows and inset panels.
  static const Color surfaceMuted = Color(0xFFF7F8F8);

  /// Primary reading colour.
  static const Color textPrimary = Color(0xFF0F1111);

  /// Muted / secondary reading colour.
  static const Color textSecondary = Color(0xFF565959);

  /// Confirmation and in-stock messaging.
  static const Color success = Color(0xFF007600);

  /// Errors, validation and destructive actions.
  static const Color error = Color(0xFFB12704);
  static const Color errorContainer = Color(0xFFFFDAD6);

  /// Inline links.
  static const Color link = Color(0xFF007185);

  /// Hairline borders and dividers.
  static const Color border = Color(0xFFD5D9D9);

  /// Deal / savings badge background.
  static const Color dealRed = Color(0xFFCC0C39);

  /// Filled rating stars.
  static const Color star = Color(0xFFFFA41C);

  /// Empty rating stars.
  static const Color starEmpty = Color(0xFFE3E6E6);

  /// Disabled control backgrounds.
  static const Color disabled = Color(0xFFE7E9E9);

  /// Soft highlight behind selected chips and deal icons.
  static const Color accentSoft = Color(0xFFFFF3D6);

  /// Material 3 colour scheme derived from the brand tokens.
  static final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: accentOrange,
    brightness: Brightness.light,
    primary: accentOrange,
    onPrimary: textPrimary,
    primaryContainer: accentSoft,
    onPrimaryContainer: textPrimary,
    secondary: secondaryNavy,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFDDE5EE),
    onSecondaryContainer: textPrimary,
    tertiary: accentYellow,
    onTertiary: textPrimary,
    error: error,
    onError: Colors.white,
    errorContainer: errorContainer,
    onErrorContainer: const Color(0xFF410002),
    surface: surface,
    onSurface: textPrimary,
    onSurfaceVariant: textSecondary,
    outline: const Color(0xFF8A9196),
    outlineVariant: border,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: surfaceMuted,
    surfaceContainer: const Color(0xFFF2F4F4),
    surfaceContainerHigh: const Color(0xFFECEFF1),
    surfaceContainerHighest: const Color(0xFFE4E7E8),
  );
}
