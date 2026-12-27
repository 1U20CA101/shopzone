import 'package:material_ui/material_ui.dart';

import '../animations/app_animations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Visual emphasis of a [ShopZoneButton].
enum ShopZoneButtonVariant {
  /// Yellow call-to-action used for the primary action (e.g. Add to cart).
  primary,

  /// Orange call-to-action used for secondary emphasis (e.g. Buy now).
  accent,

  /// White button with a hairline border for low-emphasis actions.
  outline,

  /// Borderless text button for inline or tertiary actions.
  text,
}

/// The single button component used across ShopZone.
///
/// Handles variants, icons, full-width layout, disabled and loading states so
/// screens never hand-roll button styling.
class ShopZoneButton extends StatelessWidget {
  const ShopZoneButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ShopZoneButtonVariant.primary,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.fullWidth = false,
    this.dense = false,
  });

  /// Text shown inside the button.
  final String label;

  /// Tap handler. A `null` handler renders the disabled state.
  final VoidCallback? onPressed;

  /// Visual variant of the button.
  final ShopZoneButtonVariant variant;

  /// When true, replaces the label with a spinner and blocks interaction.
  final bool isLoading;

  /// Optional icon shown before the label.
  final IconData? leadingIcon;

  /// Optional icon shown after the label.
  final IconData? trailingIcon;

  /// Whether the button stretches to the available width.
  final bool fullWidth;

  /// Compact 40px-tall variant for product cards and dense toolbars.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final _ButtonPalette palette = _paletteFor(variant, isLoading: isLoading);
    final bool isEnabled = onPressed != null && !isLoading;

    final ButtonStyle style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? palette.disabledBackground
            : palette.background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? palette.disabledForeground
            : palette.foreground,
      ),
      overlayColor: WidgetStatePropertyAll<Color?>(palette.overlay),
      elevation: const WidgetStatePropertyAll<double?>(0),
      shadowColor: const WidgetStatePropertyAll<Color?>(Colors.transparent),
      minimumSize: WidgetStatePropertyAll<Size?>(Size(56, dense ? 40 : 48)),
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry?>(
        EdgeInsets.symmetric(
          horizontal: variant == ShopZoneButtonVariant.text
              ? AppSpacing.md
              : (dense ? AppSpacing.md : AppSpacing.xxl),
        ),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder?>(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle?>(AppTypography.button),
      side: WidgetStatePropertyAll<BorderSide?>(palette.border),
      tapTargetSize: MaterialTapTargetSize.padded,
      animationDuration: AppDurations.fast,
    );

    final Widget content = AnimatedSwitcher(
      duration: AppDurations.fast,
      switchInCurve: AppCurves.standard,
      switchOutCurve: AppCurves.standard,
      child: isLoading
          ? SizedBox(
              key: const ValueKey<String>('button-loading'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: palette.foreground,
              ),
            )
          : FittedBox(
              key: const ValueKey<String>('button-content'),
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    Icon(leadingIcon, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    style: AppTypography.button.copyWith(
                      color: isEnabled
                          ? palette.foreground
                          : palette.disabledForeground,
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(trailingIcon, size: 18),
                  ],
                ],
              ),
            ),
    );

    final Widget button = variant == ShopZoneButtonVariant.text
        ? TextButton(
            onPressed: isEnabled ? onPressed : null,
            style: style,
            child: content,
          )
        : ElevatedButton(
            onPressed: isEnabled ? onPressed : null,
            style: style,
            child: content,
          );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: dense ? 40 : 48,
      child: button,
    );
  }

  static _ButtonPalette _paletteFor(
    ShopZoneButtonVariant variant, {
    required bool isLoading,
  }) {
    switch (variant) {
      case ShopZoneButtonVariant.primary:
        return _ButtonPalette(
          background: AppColors.accentYellow,
          foreground: AppColors.textPrimary,
          disabledBackground: isLoading
              ? AppColors.accentYellow
              : AppColors.disabled,
          disabledForeground: isLoading
              ? AppColors.textPrimary
              : AppColors.textSecondary,
          overlay: const Color(0x240F1111),
          border: BorderSide.none,
        );
      case ShopZoneButtonVariant.accent:
        return _ButtonPalette(
          background: AppColors.accentOrange,
          foreground: AppColors.textPrimary,
          disabledBackground: isLoading
              ? AppColors.accentOrange
              : AppColors.disabled,
          disabledForeground: isLoading
              ? AppColors.textPrimary
              : AppColors.textSecondary,
          overlay: const Color(0x1F0F1111),
          border: BorderSide.none,
        );
      case ShopZoneButtonVariant.outline:
        return const _ButtonPalette(
          background: AppColors.surface,
          foreground: AppColors.textPrimary,
          disabledBackground: AppColors.surfaceMuted,
          disabledForeground: AppColors.textSecondary,
          overlay: Color(0x0F0F1111),
          border: BorderSide(color: AppColors.border),
        );
      case ShopZoneButtonVariant.text:
        return _ButtonPalette(
          background: Colors.transparent,
          foreground: AppColors.link,
          disabledBackground: Colors.transparent,
          disabledForeground: isLoading
              ? AppColors.link
              : AppColors.textSecondary,
          overlay: const Color(0x14007185),
          border: BorderSide.none,
        );
    }
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.foreground,
    required this.disabledBackground,
    required this.disabledForeground,
    required this.overlay,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color disabledBackground;
  final Color disabledForeground;
  final Color overlay;
  final BorderSide border;
}
