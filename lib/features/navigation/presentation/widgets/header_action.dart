import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';

/// Two-line text button used on the navy storefront header.
///
/// Renders either a labelled action (`headline` above `title`, with an optional
/// leading widget) or a compact icon-only action when [title] is omitted.
/// Icon-only actions must provide a [tooltip] so they remain discoverable and
/// accessible.
class HeaderNavButton extends StatelessWidget {
  const HeaderNavButton({
    super.key,
    required this.onTap,
    this.icon,
    this.leading,
    this.headline,
    this.title,
    this.tooltip,
    this.semanticLabel,
    this.iconSize = 24,
  }) : assert(
         icon != null || leading != null || title != null,
         'HeaderNavButton needs an icon, a leading widget or a title.',
       );

  /// Tap handler.
  final VoidCallback onTap;

  /// Icon shown before the labels, or alone when [title] is omitted.
  final IconData? icon;

  /// Custom leading widget (for example the cart icon with its badge).
  final Widget? leading;

  /// Small muted line above [title], e.g. `Hello, sign in`.
  final String? headline;

  /// Bold main label, e.g. `Account & Lists`. Omit for icon-only actions.
  final String? title;

  /// Tooltip shown on hover. Required for icon-only actions.
  final String? tooltip;

  /// Explicit accessibility label. Defaults to [tooltip] for icon-only buttons.
  final String? semanticLabel;

  /// Size of [icon]. Ignored when [leading] is provided.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final bool iconOnly = title == null && headline == null;
    final Widget? leadingWidget =
        leading ??
        (icon == null ? null : Icon(icon, size: iconSize, color: Colors.white));

    final Widget content;
    if (iconOnly) {
      content = SizedBox(
        width: 40,
        height: 40,
        child: Center(child: leadingWidget),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingWidget != null) ...[
            leadingWidget,
            const SizedBox(width: AppSpacing.sm),
          ],
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (headline != null)
                Text(
                  headline!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.inter(
                    fontSize: 11,
                    height: 1.25,
                    color: const Color(0xFFD5DBDB),
                  ),
                ),
              if (title != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    final Widget button = HoverTappable(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xs)),
      hoverColor: const Color(0x1FFFFFFF),
      splashColor: const Color(0x33FFFFFF),
      padding: EdgeInsets.symmetric(
        horizontal: iconOnly ? 2 : AppSpacing.sm,
        vertical: 4,
      ),
      semanticLabel: iconOnly ? (semanticLabel ?? tooltip) : semanticLabel,
      child: content,
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
