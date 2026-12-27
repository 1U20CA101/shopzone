import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Consistent section heading with an optional supporting line and action.
///
/// Used by home sections, listing headers and account pages once their routes
/// are implemented. The action is only rendered when both [actionLabel] and
/// [onAction] are provided, so there are never dead links.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.onDark = false,
  });

  /// Section title.
  final String title;

  /// Optional supporting copy shown below the title.
  final String? subtitle;

  /// Label for the trailing action, e.g. `See all`.
  final String? actionLabel;

  /// Handler for the trailing action.
  final VoidCallback? onAction;

  /// Icon shown after the action label.
  final IconData actionIcon;

  /// Adjusts colours for dark surfaces such as the hero carousel.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? label = actionLabel;
    final String? supporting = subtitle;
    final Color titleColor = onDark ? Colors.white : AppColors.textPrimary;
    final Color subtitleColor = onDark
        ? Colors.white70
        : AppColors.textSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(color: titleColor),
              ),
              if (supporting != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  supporting,
                  style: textTheme.bodyMedium?.copyWith(color: subtitleColor),
                ),
              ],
            ],
          ),
        ),
        if (label != null && onAction != null) ...[
          const SizedBox(width: AppSpacing.md),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: onDark ? AppColors.accentYellow : AppColors.link,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              minimumSize: const Size(44, 40),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                const SizedBox(width: 4),
                Icon(actionIcon, size: 16),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
