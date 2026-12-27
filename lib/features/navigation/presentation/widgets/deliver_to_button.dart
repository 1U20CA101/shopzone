import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/delivery_location.dart';
import '../providers/navigation_providers.dart';
import 'header_action.dart';

/// Header action showing the current delivery destination.
///
/// Tapping it opens the location picker through [onPressed].
class DeliverToButton extends ConsumerWidget {
  const DeliverToButton({super.key, required this.onPressed});

  /// Opens the delivery location picker.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DeliveryLocation location = ref.watch(deliveryLocationProvider);
    return HeaderNavButton(
      onTap: onPressed,
      icon: Icons.location_on_outlined,
      iconSize: 22,
      headline: 'Deliver to',
      title: location.shortLabel,
      tooltip: 'Change delivery location',
      semanticLabel:
          'Deliver to ${location.fullLabel}. Change delivery location',
    );
  }
}
