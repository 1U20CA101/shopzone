import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopzone/core/storage/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    storage = StorageService(preferences);
  });

  test('stores and reads primitive values', () async {
    expect(await storage.setString('name', 'ShopZone'), isTrue);
    expect(await storage.setBool('flag', true), isTrue);
    expect(await storage.setInt('count', 3), isTrue);
    expect(await storage.setDouble('ratio', 1.5), isTrue);
    expect(await storage.setStringList('tags', <String>['a', 'b']), isTrue);

    expect(storage.getString('name'), 'ShopZone');
    expect(storage.getBool('flag'), isTrue);
    expect(storage.getInt('count'), 3);
    expect(storage.getDouble('ratio'), 1.5);
    expect(storage.getStringList('tags'), <String>['a', 'b']);
    expect(storage.containsKey('name'), isTrue);

    expect(await storage.remove('name'), isTrue);
    expect(storage.getString('name'), isNull);
    expect(storage.containsKey('name'), isFalse);
  });

  test('round-trips JSON maps and lists', () async {
    await storage.setJson('cart', <String, Object?>{
      'items': <Object?>[
        <String, Object?>{'id': 'p-1', 'quantity': 2},
      ],
      'count': 2,
    });
    await storage.setJson('recent', <Object?>['p-1', 'p-2']);

    expect(storage.getJsonMap('cart'), <String, Object?>{
      'items': <Object?>[
        <String, Object?>{'id': 'p-1', 'quantity': 2},
      ],
      'count': 2,
    });
    expect(storage.getJsonList('recent'), <Object?>['p-1', 'p-2']);
    expect(storage.getJsonMap('missing'), isNull);
    expect(storage.getJsonList('missing'), isNull);
  });

  test('ignores malformed JSON instead of throwing', () async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString('broken-map', '{not json');
    await preferences.setString('object-value', '{"not": "a list"}');
    await preferences.setString('array-value', '["p-1"]');
    await preferences.setString('empty', '');

    expect(storage.getJsonMap('broken-map'), isNull);
    expect(storage.getJsonList('broken-map'), isNull);
    expect(storage.getJsonMap('object-value'), <String, Object?>{
      'not': 'a list',
    });
    expect(storage.getJsonList('object-value'), isNull);
    expect(storage.getJsonMap('array-value'), isNull);
    expect(storage.getJsonList('array-value'), <Object?>['p-1']);
    expect(storage.getJsonMap('empty'), isNull);
    expect(storage.getJsonList('empty'), isNull);
  });
}
