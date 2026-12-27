import 'package:material_ui/material_ui.dart';

/// Lightweight hover + tap surface used by navigation chrome and links.
///
/// Wraps [child] in a [Material] and an [InkWell] so mouse hover, pressed,
/// focus and keyboard activation all behave like a real button. The hover
/// background is painted by the [Material] itself, which means it stays
/// visible above dark navigation bars where a plain ink splash would be
/// hidden underneath an opaque background.
class HoverTappable extends StatefulWidget {
  const HoverTappable({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.transparent,
    this.hoverColor = const Color(0x14FFFFFF),
    this.splashColor,
    this.padding = EdgeInsets.zero,
    this.borderRadius = BorderRadius.zero,
    this.semanticLabel,
  });

  /// Handler fired on click, tap or keyboard activation.
  final VoidCallback onTap;

  /// Content shown inside the tappable surface.
  final Widget child;

  /// Resting background colour.
  final Color color;

  /// Background colour while the pointer hovers over the surface.
  final Color hoverColor;

  /// Ink colour of the pressed splash. Defaults to [hoverColor].
  final Color? splashColor;

  /// Padding between the surface edge and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius applied to the background, hover and splash.
  final BorderRadius borderRadius;

  /// Optional accessibility label. When provided, the surface is announced as
  /// a single button and the semantics of [child] are excluded.
  final String? semanticLabel;

  @override
  State<HoverTappable> createState() => _HoverTappableState();
}

class _HoverTappableState extends State<HoverTappable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Widget surface = Material(
      color: _hovered ? widget.hoverColor : widget.color,
      borderRadius: widget.borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (bool hovering) {
          if (hovering != _hovered) {
            setState(() => _hovered = hovering);
          }
        },
        borderRadius: widget.borderRadius,
        mouseCursor: SystemMouseCursors.click,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        focusColor: widget.hoverColor,
        splashColor: widget.splashColor ?? widget.hoverColor,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    final String? label = widget.semanticLabel;
    if (label == null) return surface;

    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: surface,
    );
  }
}
