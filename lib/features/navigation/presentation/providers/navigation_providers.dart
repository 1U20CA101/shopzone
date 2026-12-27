import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/storage_service.dart';
import '../../../catalog/domain/models/product_category.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/models/delivery_location.dart';
import '../../domain/models/nav_department.dart';

/// Departments offered by the navigation chrome.
///
/// Derived from the catalog's live departments once they load, with the
/// bundled defaults used while loading or if the catalog request fails. The
/// widgets already read the list through this provider.
final navDepartmentsProvider = Provider<List<NavDepartment>>((Ref ref) {
  final List<ProductCategory>? categories = ref.watch(categoriesProvider).value;
  if (categories == null || categories.isEmpty) return kNavDepartments;
  return <NavDepartment>[
    for (final ProductCategory category in categories)
      NavDepartment(id: category.id, label: category.name, icon: category.icon),
  ];
});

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
