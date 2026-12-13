/// ============================================================================
/// DROPDOWN PLAYGROUND DATA
/// ============================================================================
///
/// Données de démonstration utilisées par les différents tests Dropdown.
///
/// Organisation :
///
/// Pays
// ignore: dangling_library_doc_comments
///   └── Régions
// ignore: dangling_library_doc_comments
///         └── Villes
// ignore: dangling_library_doc_comments
///
// ignore: dangling_library_doc_comments
/// Les modèles sont publics afin de pouvoir être utilisés par :
// ignore: dangling_library_doc_comments
/// - dropdown_playground.dart
// ignore: dangling_library_doc_comments
/// - dropdown_linked_test.dart
// ignore: dangling_library_doc_comments
/// - d'autres tests Dropdown éventuels.
// ignore: dangling_library_doc_comments
/// ============================================================================

/// ============================================================================
/// PLAYGROUND ITEM
/// ============================================================================

class DropdownPlaygroundItem {
  const DropdownPlaygroundItem({
    required this.id,
    required this.name,
    required this.description,
    required this.country,
  });

  final int id;
  final String name;
  final String description;
  final String country;
}

/// ============================================================================
/// COUNTRY
/// ============================================================================

class DropdownPlaygroundCountry {
  const DropdownPlaygroundCountry({required this.id, required this.name});

  final int id;
  final String name;
}

/// ============================================================================
/// REGION
/// ============================================================================

class DropdownPlaygroundRegion {
  const DropdownPlaygroundRegion({
    required this.id,
    required this.countryId,
    required this.name,
  });

  final int id;
  final int countryId;
  final String name;
}

/// ============================================================================
/// CITY
/// ============================================================================

class DropdownPlaygroundCity {
  const DropdownPlaygroundCity({
    required this.id,
    required this.regionId,
    required this.name,
  });

  final int id;
  final int regionId;
  final String name;
}

/// ============================================================================
/// DATA
/// ============================================================================

abstract final class DropdownPlaygroundData {
  /// --------------------------------------------------------------------------
  /// Pays
  /// --------------------------------------------------------------------------

  static const List<DropdownPlaygroundCountry> countries = [
    DropdownPlaygroundCountry(id: 1, name: 'Burkina Faso'),
    DropdownPlaygroundCountry(id: 2, name: 'Côte d’Ivoire'),
    DropdownPlaygroundCountry(id: 3, name: 'Ghana'),
  ];

  /// --------------------------------------------------------------------------
  /// Régions
  /// --------------------------------------------------------------------------

  static const List<DropdownPlaygroundRegion> regions = [
    // Burkina Faso
    DropdownPlaygroundRegion(id: 10, countryId: 1, name: 'Centre'),
    DropdownPlaygroundRegion(id: 11, countryId: 1, name: 'Hauts-Bassins'),
    DropdownPlaygroundRegion(id: 12, countryId: 1, name: 'Centre-Ouest'),

    // Côte d'Ivoire
    DropdownPlaygroundRegion(id: 20, countryId: 2, name: 'Abidjan'),
    DropdownPlaygroundRegion(id: 21, countryId: 2, name: 'Gbêkê'),
    DropdownPlaygroundRegion(id: 22, countryId: 2, name: 'Yamoussoukro'),

    // Ghana
    DropdownPlaygroundRegion(id: 30, countryId: 3, name: 'Greater Accra'),
    DropdownPlaygroundRegion(id: 31, countryId: 3, name: 'Ashanti'),
  ];

  /// --------------------------------------------------------------------------
  /// Villes
  /// --------------------------------------------------------------------------

  static const List<DropdownPlaygroundCity> cities = [
    // Centre - Burkina Faso
    DropdownPlaygroundCity(id: 101, regionId: 10, name: 'Ouagadougou'),

    // Hauts-Bassins - Burkina Faso
    DropdownPlaygroundCity(id: 102, regionId: 11, name: 'Bobo-Dioulasso'),

    // Centre-Ouest - Burkina Faso
    DropdownPlaygroundCity(id: 103, regionId: 12, name: 'Koudougou'),

    // Abidjan - Côte d'Ivoire
    DropdownPlaygroundCity(id: 201, regionId: 20, name: 'Abidjan'),

    // Gbêkê - Côte d'Ivoire
    DropdownPlaygroundCity(id: 202, regionId: 21, name: 'Bouaké'),

    // Yamoussoukro - Côte d'Ivoire
    DropdownPlaygroundCity(id: 203, regionId: 22, name: 'Yamoussoukro'),

    // Greater Accra - Ghana
    DropdownPlaygroundCity(id: 301, regionId: 30, name: 'Accra'),

    // Ashanti - Ghana
    DropdownPlaygroundCity(id: 302, regionId: 31, name: 'Kumasi'),
  ];

  /// --------------------------------------------------------------------------
  /// Liste générale pour le playground principal
  /// --------------------------------------------------------------------------

  static const List<DropdownPlaygroundItem> playgroundItems = [
    DropdownPlaygroundItem(
      id: 1,
      name: 'Abidjan',
      description: 'Côte d’Ivoire',
      country: 'Côte d’Ivoire',
    ),
    DropdownPlaygroundItem(
      id: 2,
      name: 'Accra',
      description: 'Ghana',
      country: 'Ghana',
    ),
    DropdownPlaygroundItem(
      id: 3,
      name: 'Bamako',
      description: 'Mali',
      country: 'Mali',
    ),
    DropdownPlaygroundItem(
      id: 4,
      name: 'Banjul',
      description: 'Gambie',
      country: 'Gambie',
    ),
    DropdownPlaygroundItem(
      id: 5,
      name: 'Bobo-Dioulasso',
      description: 'Burkina Faso',
      country: 'Burkina Faso',
    ),
    DropdownPlaygroundItem(
      id: 6,
      name: 'Conakry',
      description: 'Guinée',
      country: 'Guinée',
    ),
    DropdownPlaygroundItem(
      id: 7,
      name: 'Dakar',
      description: 'Sénégal',
      country: 'Sénégal',
    ),
    DropdownPlaygroundItem(
      id: 8,
      name: 'Kampala',
      description: 'Ouganda',
      country: 'Ouganda',
    ),
    DropdownPlaygroundItem(
      id: 9,
      name: 'Kigali',
      description: 'Rwanda',
      country: 'Rwanda',
    ),
    DropdownPlaygroundItem(
      id: 10,
      name: 'Kumasi',
      description: 'Ghana',
      country: 'Ghana',
    ),
    DropdownPlaygroundItem(
      id: 11,
      name: 'Lomé',
      description: 'Togo',
      country: 'Togo',
    ),
    DropdownPlaygroundItem(
      id: 12,
      name: 'Monrovia',
      description: 'Liberia',
      country: 'Liberia',
    ),
    DropdownPlaygroundItem(
      id: 13,
      name: 'Nairobi',
      description: 'Kenya',
      country: 'Kenya',
    ),
    DropdownPlaygroundItem(
      id: 14,
      name: 'Niamey',
      description: 'Niger',
      country: 'Niger',
    ),
    DropdownPlaygroundItem(
      id: 15,
      name: 'Ouagadougou',
      description: 'Burkina Faso',
      country: 'Burkina Faso',
    ),
    DropdownPlaygroundItem(
      id: 16,
      name: 'Yamoussoukro',
      description: 'Côte d’Ivoire',
      country: 'Côte d’Ivoire',
    ),
  ];
}
