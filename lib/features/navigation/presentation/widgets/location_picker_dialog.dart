import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../domain/models/delivery_location.dart';
import '../providers/navigation_providers.dart';

/// Dialog that lets the shopper choose a delivery destination.
///
/// Pops with the selected [DeliveryLocation], or `null` when cancelled.
class LocationPickerDialog extends ConsumerWidget {
  const LocationPickerDialog({super.key});

  /// Opens the picker and resolves to the chosen location, if any.
  static Future<DeliveryLocation?> show(BuildContext context) {
    return showDialog<DeliveryLocation>(
      context: context,
      builder: (BuildContext context) => const LocationPickerDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DeliveryLocation current = ref.watch(deliveryLocationProvider);

    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.lg,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.accentText,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose your location',
                          style: AppTypography.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Delivery options and speeds may vary by location.',
                          style: AppTypography.caption.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  children: [
                    for (final DeliveryLocation preset
                        in DeliveryLocation.presets)
                      _LocationOption(
                        location: preset,
                        selected: preset == current,
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Saved on this device for next time.',
                      style: AppTypography.caption,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationOption extends StatelessWidget {
  const _LocationOption({required this.location, required this.selected});

  final DeliveryLocation location;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return HoverTappable(
      onTap: () => Navigator.of(context).pop(location),
      color: selected ? AppColors.accentSoft : Colors.transparent,
      hoverColor: selected ? AppColors.accentSoft : AppColors.surfaceMuted,
      splashColor: const Color(0x1F0F1111),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.md,
      ),
      semanticLabel: '${location.fullLabel}${selected ? ', selected' : ''}',
      child: Row(
        children: [
          const Icon(
            Icons.location_city_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${location.city}, ${location.region}',
                  style: AppTypography.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'ZIP ${location.postalCode}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 22,
            color: selected ? AppColors.accentText : const Color(0xFFB4B9B9),
          ),
        ],
      ),
    );
  }
}
