/// A delivery destination remembered on the device.
///
/// The storefront header shows this as "Deliver to" followed by the city and
/// postal code, and remembers the shopper's choice between visits.
class DeliveryLocation {
  const DeliveryLocation({
    required this.city,
    required this.region,
    required this.postalCode,
  });

  /// City name, e.g. `New York`.
  final String city;

  /// State or region code, e.g. `NY`.
  final String region;

  /// Postal / ZIP code, e.g. `10001`.
  final String postalCode;

  /// Compact label shown in the header, e.g. `New York 10001`.
  String get shortLabel => '$city $postalCode';

  /// Full label shown in pickers, e.g. `New York, NY 10001`.
  String get fullLabel => '$city, $region $postalCode';

  /// Destination used before the shopper picks one.
  static const DeliveryLocation defaultLocation = DeliveryLocation(
    city: 'New York',
    region: 'NY',
    postalCode: '10001',
  );

  /// Preset destinations offered by the location picker.
  static const List<DeliveryLocation> presets = <DeliveryLocation>[
    defaultLocation,
    DeliveryLocation(city: 'Los Angeles', region: 'CA', postalCode: '90001'),
    DeliveryLocation(city: 'Chicago', region: 'IL', postalCode: '60601'),
    DeliveryLocation(city: 'Austin', region: 'TX', postalCode: '78701'),
    DeliveryLocation(city: 'Seattle', region: 'WA', postalCode: '98101'),
  ];

  /// Serialises the location for local storage.
  Map<String, Object?> toJson() => <String, Object?>{
    'city': city,
    'region': region,
    'postalCode': postalCode,
  };

  /// Parses stored JSON, returning `null` when any field is missing or blank.
  static DeliveryLocation? tryParse(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final Object? city = json['city'];
    final Object? region = json['region'];
    final Object? postalCode = json['postalCode'];
    if (city is! String || region is! String || postalCode is! String) {
      return null;
    }
    if (city.trim().isEmpty ||
        region.trim().isEmpty ||
        postalCode.trim().isEmpty) {
      return null;
    }
    return DeliveryLocation(city: city, region: region, postalCode: postalCode);
  }

  @override
  bool operator ==(Object other) {
    return other is DeliveryLocation &&
        other.city == city &&
        other.region == region &&
        other.postalCode == postalCode;
  }

  @override
  int get hashCode => Object.hash(city, region, postalCode);
}
