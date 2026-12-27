import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/core/constants/storage_keys.dart';
import 'package:shopzone/core/storage/storage_service.dart';
import 'package:shopzone/features/navigation/domain/models/delivery_location.dart';
import 'package:shopzone/features/navigation/presentation/providers/navigation_providers.dart';

Future<ProviderContainer> _container([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return ProviderContainer.test(
    overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
  );
}

void main() {
  group('DeliveryLocation', () {
    const DeliveryLocation austin = DeliveryLocation(
      city: 'Austin',
      region: 'TX',
      postalCode: '78701',
    );

    test('formats short and full labels', () {
      expect(austin.shortLabel, 'Austin 78701');
      expect(austin.fullLabel, 'Austin, TX 78701');
    });

    test('offers unique presets led by the default location', () {
      expect(DeliveryLocation.presets.first, DeliveryLocation.defaultLocation);
      expect(
        DeliveryLocation.presets.toSet(),
        hasLength(DeliveryLocation.presets.length),
      );
      expect(DeliveryLocation.defaultLocation.shortLabel, 'New York 10001');
    });

    test('round-trips through JSON', () {
      final Object? decoded = jsonDecode(jsonEncode(austin.toJson()));
      expect(DeliveryLocation.tryParse(decoded), austin);
    });

    test('rejects missing, malformed or blank data', () {
      expect(DeliveryLocation.tryParse(null), isNull);
      expect(DeliveryLocation.tryParse('Austin'), isNull);
      expect(DeliveryLocation.tryParse(<String, Object?>{}), isNull);
      expect(
        DeliveryLocation.tryParse(<String, Object?>{
          'city': 'Austin',
          'region': 'TX',
        }),
        isNull,
      );
      expect(
        DeliveryLocation.tryParse(<String, Object?>{
          'city': '  ',
          'region': 'TX',
          'postalCode': '78701',
        }),
        isNull,
      );
      expect(
        DeliveryLocation.tryParse(<String, Object?>{
          'city': 'Austin',
          'region': 'TX',
          'postalCode': 78701,
        }),
        isNull,
      );
    });

    test('compares by value', () {
      const DeliveryLocation copy = DeliveryLocation(
        city: 'Austin',
        region: 'TX',
        postalCode: '78701',
      );
      expect(austin, copy);
      expect(austin.hashCode, copy.hashCode);
      expect(austin, isNot(DeliveryLocation.defaultLocation));
    });
  });

  group('deliveryLocationProvider', () {
    test('defaults to New York when nothing is stored', () async {
      final ProviderContainer container = await _container();
      expect(
        container.read(deliveryLocationProvider),
        DeliveryLocation.defaultLocation,
      );
    });

    test('restores the stored location', () async {
      final ProviderContainer container = await _container(<String, Object>{
        StorageKeys.deliveryLocation: jsonEncode(<String, String>{
          'city': 'Seattle',
          'region': 'WA',
          'postalCode': '98101',
        }),
      });

      expect(
        container.read(deliveryLocationProvider),
        const DeliveryLocation(
          city: 'Seattle',
          region: 'WA',
          postalCode: '98101',
        ),
      );
    });

    test('falls back to the default when stored data is corrupt', () async {
      final ProviderContainer container = await _container(<String, Object>{
        StorageKeys.deliveryLocation: '{not valid json',
      });
      expect(
        container.read(deliveryLocationProvider),
        DeliveryLocation.defaultLocation,
      );
    });

    test('select persists the new location across containers', () async {
      final ProviderContainer first = await _container();
      const DeliveryLocation austin = DeliveryLocation(
        city: 'Austin',
        region: 'TX',
        postalCode: '78701',
      );
      first.read(deliveryLocationProvider.notifier).select(austin);
      expect(first.read(deliveryLocationProvider), austin);

      // Let the fire-and-forget write reach SharedPreferences.
      await Future<void>.delayed(Duration.zero);

      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final StorageService storage = StorageService(preferences);
      expect(
        DeliveryLocation.tryParse(
          storage.getJsonMap(StorageKeys.deliveryLocation),
        ),
        austin,
      );

      // A fresh container reading the same preferences restores the choice.
      final ProviderContainer second = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      expect(second.read(deliveryLocationProvider), austin);
    });

    test('selecting the current location is a no-op', () async {
      final ProviderContainer container = await _container();
      container
          .read(deliveryLocationProvider.notifier)
          .select(DeliveryLocation.defaultLocation);
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(deliveryLocationProvider),
        DeliveryLocation.defaultLocation,
      );
    });
  });
}
