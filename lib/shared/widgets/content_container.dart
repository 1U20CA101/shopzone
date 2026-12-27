import 'package:material_ui/material_ui.dart';

import '../../core/utils/responsive.dart';

/// Centres page content and applies responsive horizontal gutters.
///
/// Every full-width section in ShopZone should wrap its content in this
/// container so laptop and desktop layouts share the same readable measure.
class ContentContainer extends StatelessWidget {
  const ContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 1440,
    this.padding,
  });

  /// Content placed inside the container.
  final Widget child;

  /// Maximum width of the content area before it is centred.
  final double maxWidth;

  /// Optional padding override. Defaults to breakpoint-based horizontal
  /// gutters (16 / 24 / 32 / 40 px).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final EdgeInsetsGeometry resolvedPadding =
        padding ??
        EdgeInsets.symmetric(
          horizontal: Responsive.value<double>(
            context,
            mobile: 16,
            tablet: 24,
            laptop: 32,
            desktop: 40,
          ),
        );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: resolvedPadding, child: child),
        ),
      ),
    );
  }
}
