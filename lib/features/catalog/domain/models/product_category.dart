import 'package:material_ui/material_ui.dart';

/// A top-level shop department such as Electronics or Home & Kitchen.
///
/// Departments drive the home category grid, the listing filters, the
/// navigation drawer and search scoping.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.imageUrl,
  });

  /// URL-safe identifier, e.g. `home-kitchen`.
  final String id;

  /// Display name, e.g. `Home & Kitchen`.
  final String name;

  /// One-line description shown on category cards.
  final String tagline;

  /// Icon used in compact navigation surfaces.
  final IconData icon;

  /// Hero image shown on category tiles and landing cards.
  final String imageUrl;

  /// Decodes a category payload from the REST API or mock data.
  factory ProductCategory.fromJson(Object? json, {IconData? fallbackIcon}) {
    final Map<String, Object?> map = _asMap(json);
    return ProductCategory(
      id: _asString(map['id']),
      name: _asString(map['name']),
      tagline: _asString(map['tagline']),
      icon: fallbackIcon ?? Icons.category_outlined,
      imageUrl: _asString(map['imageUrl']),
    );
  }

  /// Serialises the category for storage and API payloads.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'tagline': tagline,
      'imageUrl': imageUrl,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ProductCategory && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ProductCategory($id)';
}

Map<String, Object?> _asMap(Object? json) {
  if (json is Map<String, Object?>) return json;
  if (json is Map<Object?, Object?>) return json.cast<String, Object?>();
  return const <String, Object?>{};
}

String _asString(Object? value, [String fallback = '']) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return fallback;
}
