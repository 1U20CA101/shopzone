import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography scale for ShopZone, set in Inter.
///
/// Font files are bundled under `assets/google_fonts/` and runtime fetching is
/// disabled in `main()`, so the type system works fully offline.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Core Material text theme wired into [ThemeData.textTheme].
  static final TextTheme textTheme = TextTheme(
    displayLarge: _style(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.12,
      letterSpacing: -0.8,
    ),
    displayMedium: _style(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -0.6,
    ),
    displaySmall: _style(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.4,
    ),
    headlineLarge: _style(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.22,
      letterSpacing: -0.3,
    ),
    headlineMedium: _style(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.2,
    ),
    headlineSmall: _style(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.3,
      letterSpacing: -0.1,
    ),
    titleLarge: _style(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
    titleMedium: _style(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ),
    titleSmall: _style(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
    bodyLarge: _style(fontSize: 16, fontWeight: FontWeight.w400, height: 1.55),
    bodyMedium: _style(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
    bodySmall: _style(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.textSecondary,
    ),
    labelLarge: _style(fontSize: 14, fontWeight: FontWeight.w700, height: 1.3),
    labelMedium: _style(fontSize: 12, fontWeight: FontWeight.w600, height: 1.3),
    labelSmall: _style(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.25,
      letterSpacing: 0.2,
    ),
  );

  /// Small uppercase kicker used above section titles.
  static final TextStyle eyebrow = _style(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 1.2,
    color: AppColors.accentText,
  );

  /// Secondary body copy for descriptions and supporting information.
  static final TextStyle bodySecondary = _style(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.textSecondary,
  );

  /// Captions, helper text and metadata.
  static final TextStyle caption = _style(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  /// Brand wordmark typeface (Inter ExtraBold) scaled to any logo size.
  static TextStyle wordmark({required double fontSize}) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.05,
      letterSpacing: -0.6,
    );
  }

  /// Uncoloured button label; foreground colour comes from the button theme.
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.1,
  );

  /// Small bold label used for badges and chips.
  static final TextStyle badge = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.2,
  );

  /// Prominent current price.
  static final TextStyle priceLarge = _style(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.5,
  );

  /// Default product price.
  static final TextStyle priceMedium = _style(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.2,
  );

  /// Compact price for cards and cart rows.
  static final TextStyle priceSmall = _style(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  /// Previous price, rendered with a strike-through.
  static final TextStyle priceStrike = _style(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.2,
    color: AppColors.textSecondary,
  ).copyWith(decoration: TextDecoration.lineThrough);

  /// Inline text link.
  static final TextStyle link = _style(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.link,
  );

  /// Inter style at an arbitrary size and weight for navigation chrome and
  /// compact labels. Only bundled weights (400, 500, 600, 700, 800) should be
  /// requested because runtime font fetching is disabled.
  static TextStyle inter({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color color = AppColors.textPrimary,
  }) {
    return _style(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
