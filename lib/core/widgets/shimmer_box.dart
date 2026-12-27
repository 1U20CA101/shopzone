import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Animated skeleton placeholder used while real content loads.
///
/// Wraps Shimmer's gradient sweep around a neutral rounded block. Compose
/// several boxes to build product card or details skeletons.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = AppRadius.smAll,
  });

  /// Fixed width; when omitted the box fills the available width.
  final double? width;

  /// Height of the placeholder block.
  final double height;

  /// Corner radius of the placeholder block.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final Color highlight =
        Color.lerp(AppColors.disabled, Colors.white, 0.7) ?? Colors.white;

    return ExcludeSemantics(
      child: Shimmer.fromColors(
        baseColor: AppColors.disabled,
        highlightColor: highlight,
        period: const Duration(milliseconds: 1400),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}
