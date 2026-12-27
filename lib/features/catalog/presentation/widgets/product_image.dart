import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

/// Allows tests to bypass network image loading and render the bundled
/// artwork fallback directly. Overridden to `false` in widget tests.
final networkImagesEnabledProvider = Provider<bool>((Ref ref) => true);

/// Product image with a shimmer placeholder and a branded artwork fallback.
///
/// Remote images are loaded through [CachedNetworkImage]. When the URL is
/// empty, the image fails to load or network images are disabled (tests), a
/// deterministic illustrated tile is shown instead so cards never break.
class ProductImage extends ConsumerWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.seed,
    this.icon = Icons.shopping_bag_outlined,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.fallbackArtwork = true,
  });

  /// Remote image URL, or an empty string when unavailable.
  final String url;

  /// Stable seed (usually the product id) used to pick fallback colours.
  final String seed;

  /// Icon drawn on the fallback artwork.
  final IconData icon;

  /// How the image fills its box.
  final BoxFit fit;

  /// Accessibility label describing the image.
  final String? semanticLabel;

  /// Whether the illustrated fallback should be shown when no image loads.
  final bool fallbackArtwork;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url.isEmpty || !ref.watch(networkImagesEnabledProvider)) {
      return _wrap(
        fallbackArtwork
            ? ProductArtwork(seed: seed, icon: icon)
            : const ColoredBox(color: AppColors.surfaceMuted),
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel ?? 'Product image',
      child: CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 220),
        fadeOutDuration: const Duration(milliseconds: 90),
        placeholder: (BuildContext context, String url) =>
            const _ImagePlaceholder(),
        errorWidget: (BuildContext context, String url, Object error) {
          return fallbackArtwork
              ? ProductArtwork(seed: seed, icon: icon)
              : const ColoredBox(color: AppColors.surfaceMuted);
        },
      ),
    );
  }

  Widget _wrap(Widget child) {
    return Semantics(
      image: true,
      label: semanticLabel ?? 'Product image',
      child: child,
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final Color highlight =
        Color.lerp(AppColors.disabled, Colors.white, 0.7) ?? Colors.white;
    return ExcludeSemantics(
      child: Shimmer.fromColors(
        baseColor: AppColors.disabled,
        highlightColor: highlight,
        child: const SizedBox.expand(child: ColoredBox(color: Colors.white)),
      ),
    );
  }
}

/// Deterministic illustrated tile used when a product photo is unavailable.
///
/// Colours and the decorative shape are derived from [seed], so every product
/// gets a distinct but on-brand placeholder.
class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    super.key,
    required this.seed,
    this.icon = Icons.shopping_bag_outlined,
  });

  /// Stable seed controlling the palette and composition.
  final String seed;

  /// Category or product icon drawn in the centre.
  final IconData icon;

  static const List<List<Color>> _palettes = <List<Color>>[
    <Color>[Color(0xFFE8F0FE), Color(0xFFC7DBFF)],
    <Color>[Color(0xFFFFF1DC), Color(0xFFFFD9A8)],
    <Color>[Color(0xFFE7F6EF), Color(0xFFBFE5D2)],
    <Color>[Color(0xFFF3ECFB), Color(0xFFDCC9F5)],
    <Color>[Color(0xFFFFECEC), Color(0xFFF8C9C9)],
    <Color>[Color(0xFFE6F4F8), Color(0xFFBDE1EC)],
    <Color>[Color(0xFFF6F1E7), Color(0xFFE3D5BC)],
  ];

  static const List<Color> _inks = <Color>[
    Color(0xFF2F5DA8),
    Color(0xFFB5651D),
    Color(0xFF1F7A54),
    Color(0xFF6A3FA0),
    Color(0xFFB03A3A),
    Color(0xFF1F6E86),
    Color(0xFF7A5B2E),
  ];

  int get _hash {
    int value = 7;
    for (final int unit in seed.codeUnits) {
      value = (value * 31 + unit) & 0x7fffffff;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final int hash = _hash;
    final int index = hash % _palettes.length;
    final List<Color> palette = _palettes[index];
    final Color ink = _inks[index];
    final double shift = ((hash >> 3) % 9) / 10;

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double side = constraints.biggest.shortestSide;
          final double iconSize = (side * 0.32).clamp(22.0, 88.0);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  right: -side * 0.18,
                  top: -side * 0.22,
                  child: _Circle(
                    size: side * (0.62 + shift * 0.2),
                    color: ink.withValues(alpha: 0.08),
                  ),
                ),
                Positioned(
                  left: -side * 0.14,
                  bottom: -side * 0.2,
                  child: _Circle(
                    size: side * 0.52,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                Center(
                  child: Container(
                    width: iconSize * 1.75,
                    height: iconSize * 1.75,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x140F1111),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: iconSize, color: ink),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Illustrated placeholder used for category tiles without a loaded photo.
class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({
    super.key,
    required this.seed,
    required this.icon,
    this.label,
  });

  final String seed;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ProductArtwork(seed: seed, icon: icon),
        if (label != null)
          Positioned(
            left: AppSpacing.sm,
            bottom: AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.86),
                borderRadius: AppRadius.xsAll,
              ),
              child: Text(
                label!,
                style: AppTypography.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
