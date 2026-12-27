import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/core/constants/storage_keys.dart';
import 'package:shopzone/core/storage/storage_service.dart';
import 'package:shopzone/features/search/presentation/providers/recent_searches_provider.dart';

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
  group('recentSearchesProvider', () {
    test('starts empty when nothing is stored', () async {
      final ProviderContainer container = await _container();
      expect(container.read(recentSearchesProvider), isEmpty);
    });

    test('restores stored searches and ignores junk entries', () async {
      final ProviderContainer container = await _container(<String, Object>{
        StorageKeys.recentSearches: jsonEncode(<Object?>[
          ' headphones ',
          42,
          '',
          '  ',
          'laptop',
        ]),
      });
      expect(container.read(recentSearchesProvider), <String>[
        'headphones',
        'laptop',
      ]);
    });

    test('tolerates corrupt storage', () async {
      final ProviderContainer container = await _container(<String, Object>{
        StorageKeys.recentSearches: 'not json',
      });
      expect(container.read(recentSearchesProvider), isEmpty);
    });

    test('keeps only the newest maxItems entries from storage', () async {
      final List<String> stored = <String>[
        for (int i = 0; i < RecentSearchesController.maxItems + 4; i++)
          'query $i',
      ];
      final ProviderContainer container = await _container(<String, Object>{
        StorageKeys.recentSearches: jsonEncode(stored),
      });
      expect(
        container.read(recentSearchesProvider),
        stored.take(RecentSearchesController.maxItems).toList(),
      );
    });

    test('add trims, dedupes case-insensitively and moves to front', () async {
      final ProviderContainer container = await _container();
      final RecentSearchesController controller = container.read(
        recentSearchesProvider.notifier,
      );

      controller.add('  Headphones ');
      controller.add('Laptop');
      controller.add('headphones');

      expect(container.read(recentSearchesProvider), <String>[
        'headphones',
        'Laptop',
      ]);
    });

    test('add ignores blank queries', () async {
      final ProviderContainer container = await _container();
      final RecentSearchesController controller = container.read(
        recentSearchesProvider.notifier,
      );
      controller.add('   ');
      expect(container.read(recentSearchesProvider), isEmpty);
    });

    test('add caps history at maxItems', () async {
      final ProviderContainer container = await _container();
      final RecentSearchesController controller = container.read(
        recentSearchesProvider.notifier,
      );
      for (int i = 0; i < RecentSearchesController.maxItems + 3; i++) {
        controller.add('term $i');
      }

      final List<String> history = container.read(recentSearchesProvider);
      expect(history, hasLength(RecentSearchesController.maxItems));
      expect(history.first, 'term ${RecentSearchesController.maxItems + 2}');
      expect(history, isNot(contains('term 0')));
    });

    test('remove and clear update state and persist', () async {
      final ProviderContainer container = await _container();
      final RecentSearchesController controller = container.read(
        recentSearchesProvider.notifier,
      );
      controller.add('shoes');
      controller.add('watches');
      controller.add('books');

      controller.remove('watches');
      expect(container.read(recentSearchesProvider), <String>[
        'books',
        'shoes',
      ]);

      // Removing an unknown entry keeps the list unchanged.
      controller.remove('missing');
      expect(container.read(recentSearchesProvider), <String>[
        'books',
        'shoes',
      ]);

      await Future<void>.delayed(Duration.zero);
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final StorageService storage = StorageService(preferences);
      expect(storage.getJsonList(StorageKeys.recentSearches), <String>[
        'books',
        'shoes',
      ]);

      controller.clear();
      expect(container.read(recentSearchesProvider), isEmpty);
      await Future<void>.delayed(Duration.zero);
      expect(storage.getJsonList(StorageKeys.recentSearches), isEmpty);
    });
  });
}
