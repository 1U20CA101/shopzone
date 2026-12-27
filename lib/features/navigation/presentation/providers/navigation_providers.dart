import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/storage_service.dart';
import '../../domain/models/delivery_location.dart';
import '../../domain/models/nav_department.dart';

/// Departments offered by the navigation chrome.
///
/// Phase 3 replaces this static list with repository-backed categories; the
/// widgets already read the list through this provider.
final navDepartmentsProvider = Provider<List<NavDepartment>>(
  (Ref ref) => kNavDepartments,
);

/// Selected delivery destination, persisted through [StorageService].
class DeliveryLocationController extends Notifier<DeliveryLocation> {
  @override
  DeliveryLocation build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return DeliveryLocation.tryParse(
          storage.getJsonMap(StorageKeys.deliveryLocation),
        ) ??
        DeliveryLocation.defaultLocation;
  }

  /// Stores [location] and notifies listeners so every header updates.
  void select(DeliveryLocation location) {
    if (location == state) return;
    state = location;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setJson(StorageKeys.deliveryLocation, location.toJson()),
    );
  }
}

/// The shopper's current delivery destination.
final deliveryLocationProvider =
    NotifierProvider<DeliveryLocationController, DeliveryLocation>(
      DeliveryLocationController.new,
    );

/// Number of items in the cart shown on the header's cart badge.
///
/// Phase 5 replaces this zero placeholder with the real cart controller.
final cartItemCountProvider = Provider<int>((Ref ref) => 0);
