
import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';

// =============================================================================
// FAVORITES FILTER AND SORT
// =============================================================================

/// Modes de tri disponibles pour les favoris.
enum FavoritesSortOption {
  /// Les titres sont classés par ordre alphabétique croissant.
  titleAscending,

  /// Les titres sont classés par ordre alphabétique décroissant.
  titleDescending,

  /// Les favoris les plus récents apparaissent en premier.
  newestFirst,

  /// Les favoris les plus anciens apparaissent en premier.
  oldestFirst,

  /// Les catégories sont classées par ordre alphabétique,
  /// puis les titres le sont également.
  categoryAscending,
}

/// Catégorie normalisée utilisée par les filtres de la page des favoris.
class FavoriteCategory {
  const FavoriteCategory({
    required this.id,
    required this.label,
  });

  /// Identifiant stable utilisé pour comparer les catégories.
  final String id;

  /// Libellé affiché dans l'interface.
  final String label;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FavoriteCategory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Centralise les opérations de recherche, de filtrage et de tri.
///
/// Toutes les méthodes sont pures : elles retournent de nouvelles listes
/// sans modifier les favoris transmis en entrée.
abstract final class FavoritesFilterSort {
  FavoritesFilterSort._();

  // ===========================================================================
  // CATÉGORIES
  // ===========================================================================

  /// Catégorie représentant l'ensemble des favoris.
  static const FavoriteCategory allCategory = FavoriteCategory(
    id: 'all',
    label: 'Toutes les catégories',
  );

  /// Convertit un type métier en catégorie d'affichage.
  ///
  /// Les types inconnus sont regroupés dans la catégorie "Autres".
  static FavoriteCategory categoryForType(String type) {
    switch (_normalize(type)) {
      case 'property':
      case 'villa':
      case 'immobilier':
      case 'propriete':
        return const FavoriteCategory(
          id: 'property',
          label: 'Immobilier',
        );

      case 'land':
      case 'terrain':
      case 'terrains':
        return const FavoriteCategory(
          id: 'land',
          label: 'Terrains',
        );

      case 'customer':
      case 'client':
      case 'clients':
        return const FavoriteCategory(
          id: 'customer',
          label: 'Clients',
        );

      case 'reservation':
      case 'reservations':
        return const FavoriteCategory(
          id: 'reservation',
          label: 'Réservations',
        );

      case 'document':
      case 'documents':
        return const FavoriteCategory(
          id: 'document',
          label: 'Documents',
        );

      case 'discover':
      case 'decouverte':
        return const FavoriteCategory(
          id: 'discover',
          label: 'Découverte',
        );

      default:
        return const FavoriteCategory(
          id: 'other',
          label: 'Autres',
        );
    }
  }

  /// Retourne les catégories réellement présentes dans les favoris.
  ///
  /// La catégorie "Toutes les catégories" est toujours placée en premier.
  /// Les catégories absentes de la liste ne sont pas proposées.
  static List<FavoriteCategory> availableCategories(
    List<FavoriteItem> favorites,
  ) {
    final Map<String, FavoriteCategory> categories =
        <String, FavoriteCategory>{};

    for (final FavoriteItem item in favorites) {
      final FavoriteCategory category = categoryForType(item.type);
      categories.putIfAbsent(category.id, () => category);
    }

    final List<FavoriteCategory> sorted =
        categories.values.toList(growable: false)
          ..sort(
            (FavoriteCategory a, FavoriteCategory b) =>
                _compareText(a.label, b.label),
          );

    return <FavoriteCategory>[
      allCategory,
      ...sorted,
    ];
  }

  // ===========================================================================
  // RECHERCHE
  // ===========================================================================

  /// Normalise un texte pour une recherche insensible à la casse et aux accents.
  ///
  /// Exemple :
  /// - "Réservation" devient "reservation".
  /// - "Élégant" devient "elegant".
  static String normalizeSearchText(String value) {
    return _normalize(value);
  }

  /// Indique si un favori correspond à la recherche.
  ///
  /// La recherche porte sur :
  /// - le titre ;
  /// - le sous-titre ;
  /// - le type métier ;
  /// - le libellé de la catégorie ;
  /// - les libellés et valeurs de ses détails.
  static bool matchesSearch(
    FavoriteItem item,
    String query,
  ) {
    final String normalizedQuery = normalizeSearchText(query.trim());

    if (normalizedQuery.isEmpty) {
      return true;
    }

    final List<String> searchableValues = <String>[
      item.title,
      item.subtitle ?? '',
      item.type,
      categoryForType(item.type).label,
      for (final detail in item.details) ...<String>[
        detail.label,
        detail.value,
      ],
    ];

    return searchableValues.any(
      (String value) =>
          normalizeSearchText(value).contains(normalizedQuery),
    );
  }

  // ===========================================================================
  // FILTRAGE ET TRI
  // ===========================================================================

  /// Filtre et trie les favoris pour l'affichage.
  ///
  /// [query] recherche dans les informations du favori.
  ///
  /// [categoryId] :
  /// - null ou "all" : toutes les catégories ;
  /// - toute autre valeur : uniquement la catégorie correspondante.
  ///
  /// [sortOption] définit l'ordre final.
  ///
  /// Les favoris dont la date est inconnue sont placés à la fin des tris
  /// chronologiques, afin de ne pas leur inventer de date.
  static List<FavoriteItem> apply({
    required List<FavoriteItem> favorites,
    String query = '',
    String? categoryId,
    FavoritesSortOption sortOption = FavoritesSortOption.newestFirst,
  }) {
    final String? normalizedCategoryId =
        categoryId == null || categoryId == 'all'
            ? null
            : categoryId;

    final List<FavoriteItem> result = favorites
        .where((FavoriteItem item) {
          final bool matchesCategory = normalizedCategoryId == null ||
              categoryForType(item.type).id == normalizedCategoryId;

          return matchesCategory && matchesSearch(item, query);
        })
        .toList(growable: true);

    result.sort(
      (FavoriteItem a, FavoriteItem b) => _compareFavorites(
        a,
        b,
        sortOption,
      ),
    );

    return List<FavoriteItem>.unmodifiable(result);
  }

  // ===========================================================================
  // COMPARATEURS
  // ===========================================================================

  static int _compareFavorites(
    FavoriteItem a,
    FavoriteItem b,
    FavoritesSortOption option,
  ) {
    switch (option) {
      case FavoritesSortOption.titleAscending:
        return _compareText(a.title, b.title);

      case FavoritesSortOption.titleDescending:
        return _compareText(b.title, a.title);

      case FavoritesSortOption.newestFirst:
        return _compareDates(
          a.createdAt,
          b.createdAt,
          newestFirst: true,
        );

      case FavoritesSortOption.oldestFirst:
        return _compareDates(
          a.createdAt,
          b.createdAt,
          newestFirst: false,
        );

      case FavoritesSortOption.categoryAscending:
        final FavoriteCategory categoryA = categoryForType(a.type);
        final FavoriteCategory categoryB = categoryForType(b.type);

        final int categoryComparison = _compareText(
          categoryA.label,
          categoryB.label,
        );

        if (categoryComparison != 0) {
          return categoryComparison;
        }

        return _compareText(a.title, b.title);
    }
  }

  /// Compare les dates sans attribuer de date artificielle aux anciens favoris.
  ///
  /// Une date connue passe toujours avant une date inconnue.
  static int _compareDates(
    DateTime? a,
    DateTime? b, {
    required bool newestFirst,
  }) {
    if (a == null && b == null) {
      return 0;
    }

    if (a == null) {
      return 1;
    }

    if (b == null) {
      return -1;
    }

    return newestFirst ? b.compareTo(a) : a.compareTo(b);
  }

  /// Compare deux textes sans tenir compte des accents et de la casse.
  static int _compareText(String a, String b) {
    return _normalize(a).compareTo(_normalize(b));
  }

  // ===========================================================================
  // NORMALISATION
  // ===========================================================================

  /// Met un texte en minuscules et remplace les caractères accentués courants.
  ///
  /// Cette implémentation évite d'ajouter une dépendance externe au projet.
  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('à', 'a')
        .replaceAll('á', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('å', 'a')
        .replaceAll('æ', 'ae')
        .replaceAll('ç', 'c')
        .replaceAll('è', 'e')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('ì', 'i')
        .replaceAll('í', 'i')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ñ', 'n')
        .replaceAll('ò', 'o')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('œ', 'oe')
        .replaceAll('ù', 'u')
        .replaceAll('ú', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ý', 'y')
        .replaceAll('ÿ', 'y')
        .trim();
  }
}

