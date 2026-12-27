import 'package:material_ui/material_ui.dart';

/// A shop department as presented by the navigation chrome.
///
/// Until the catalog repository lands in Phase 3, these entries drive the
/// category drawer and the search bar's department picker. They deliberately
/// carry only presentation data (id, label, icon) so the full catalog model
/// can replace them without touching navigation widgets.
class NavDepartment {
  const NavDepartment({
    required this.id,
    required this.label,
    required this.icon,
  });

  /// URL-safe identifier used in `/category/<id>` and search query strings.
  final String id;

  /// Human readable department name.
  final String label;

  /// Icon shown beside the department in menus and pickers.
  final IconData icon;
}

/// Departments shown across the storefront navigation.
const List<NavDepartment> kNavDepartments = <NavDepartment>[
  NavDepartment(
    id: 'electronics',
    label: 'Electronics',
    icon: Icons.devices_outlined,
  ),
  NavDepartment(
    id: 'computers',
    label: 'Computers',
    icon: Icons.computer_outlined,
  ),
  NavDepartment(
    id: 'mobiles',
    label: 'Mobiles',
    icon: Icons.smartphone_outlined,
  ),
  NavDepartment(
    id: 'fashion',
    label: 'Fashion',
    icon: Icons.checkroom_outlined,
  ),
  NavDepartment(
    id: 'home-kitchen',
    label: 'Home & Kitchen',
    icon: Icons.weekend_outlined,
  ),
  NavDepartment(id: 'beauty', label: 'Beauty & Care', icon: Icons.spa_outlined),
  NavDepartment(
    id: 'sports',
    label: 'Sports & Outdoors',
    icon: Icons.sports_basketball_outlined,
  ),
  NavDepartment(id: 'toys', label: 'Toys & Games', icon: Icons.toys_outlined),
  NavDepartment(id: 'books', label: 'Books', icon: Icons.menu_book_outlined),
  NavDepartment(
    id: 'grocery',
    label: 'Grocery',
    icon: Icons.local_grocery_store_outlined,
  ),
];

/// Finds a department by [id], or `null` when the id is unknown.
NavDepartment? navDepartmentById(String id) {
  for (final NavDepartment department in kNavDepartments) {
    if (department.id == id) return department;
  }
  return null;
}
