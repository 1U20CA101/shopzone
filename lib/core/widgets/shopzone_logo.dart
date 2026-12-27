import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// ShopZone brand mark and wordmark.
///
/// Uses a generic shopping-bag glyph inside a warm gradient tile, paired with
/// a two-tone "Shop" / "Zone" wordmark. No third-party logos are referenced.
class ShopZoneLogo extends StatelessWidget {
  const ShopZoneLogo({
    super.key,
    this.size = 32,
    this.onDark = false,
    this.showWordmark = true,
  });

  /// Height and width of the square brand mark.
  final double size;

  /// Whether the logo sits on a dark surface (e.g. the navy header).
  final bool onDark;

  /// Whether to show the "ShopZone" wordmark next to the mark.
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Widget mark = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFB933),
            AppColors.accentOrange,
            Color(0xFFF07800),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.shopping_bag_rounded,
        size: size * 0.58,
        color: AppColors.primaryNavy,
      ),
    );

    if (!showWordmark) {
      return Semantics(label: 'ShopZone', image: true, child: mark);
    }

    final Color wordColor = onDark ? Colors.white : AppColors.primaryNavy;
    final Color accentColor = onDark
        ? AppColors.accentOrange
        : AppColors.accentText;

    return Semantics(
      label: 'ShopZone',
      header: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * 0.3),
          Text.rich(
            TextSpan(
              style: AppTypography.wordmark(fontSize: size * 0.72),
              children: [
                TextSpan(
                  text: 'Shop',
                  style: TextStyle(color: wordColor),
                ),
                TextSpan(
                  text: 'Zone',
                  style: TextStyle(color: accentColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
