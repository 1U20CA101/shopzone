import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/animations/app_animations.dart';

/// Compact minus / value / plus control used on product details and cart rows.
///
/// The decrease button is disabled at [min] and the increase button at [max].
/// The displayed value animates with a quick cross-fade, and optional keys let
/// callers target a stepper when several appear on one screen.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.decreaseTooltip = 'Decrease quantity',
    this.increaseTooltip = 'Increase quantity',
    this.decreaseButtonKey,
    this.increaseButtonKey,
    this.valueKey,
  });

  /// Current quantity.
  final int value;

  /// Smallest selectable quantity.
  final int min;

  /// Largest selectable quantity.
  final int max;

  /// Called with the next quantity when a button is pressed.
  final ValueChanged<int> onChanged;

  /// Tooltip for the minus button.
  final String decreaseTooltip;

  /// Tooltip for the plus button.
  final String increaseTooltip;

  /// Optional key applied to the minus button.
  final Key? decreaseButtonKey;

  /// Optional key applied to the plus button.
  final Key? increaseButtonKey;

  /// Optional key applied to the value container.
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final int safeMax = max < min ? min : max;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: decreaseButtonKey,
            tooltip: decreaseTooltip,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          Container(
            key: valueKey,
            constraints: const BoxConstraints(minWidth: 34),
            alignment: Alignment.center,
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : AppDurations.fast,
              switchInCurve: AppCurves.standard,
              switchOutCurve: AppCurves.standard,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.92,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                '$value',
                key: ValueKey<int>(value),
                style: AppTypography.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ),
          IconButton(
            key: increaseButtonKey,
            tooltip: increaseTooltip,
            onPressed: value < safeMax ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
