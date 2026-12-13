
import '../models/article_item.dart';

// =============================================================================
// ARTICLES FILTER AND SORT
// =============================================================================

/// Modes de tri disponibles pour les articles.
/// Modes de tri disponibles pour les articles.
enum ArticlesSortOption {
  /// Les titres sont classés par ordre alphabétique croissant.
  titleAscending,

  /// Les titres sont classés par ordre alphabétique décroissant.
  titleDescending,

  /// Les articles les plus récents apparaissent en premier.
  newestFirst,

  /// Les articles les plus anciens apparaissent en premier.
  oldestFirst,

  /// Les catégories sont classées par ordre alphabétique croissant.
  categoryAscending,
}

/// Catégorie normalisée utilisée par les filtres des articles.
class ArticleCategory {
  const ArticleCategory({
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
        other is ArticleCategory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Centralise les opérations de recherche, de filtrage et de tri des articles.
abstract final class ArticlesFilterSort {
  ArticlesFilterSort._();

  // ===========================================================================
  // CATÉGORIES
  // ===========================================================================

  /// Catégorie représentant l'ensemble des articles.
  static const ArticleCategory allCategory = ArticleCategory(
    id: 'all',
    label: 'Toutes les catégories',
  );

  /// Convertit une catégorie métier en catégorie d'affichage.
  static ArticleCategory categoryForArticle(ArticleItem article) {
    final String normalized = _normalize(article.category);

    switch (normalized) {
      case 'actualites':
      case 'actualite':
      case 'news':
        return const ArticleCategory(
          id: 'actualites',
          label: 'Actualités',
        );

      case 'immobilier':
      case 'property':
        return const ArticleCategory(
          id: 'immobilier',
          label: 'Immobilier',
        );

      case 'conseils':
      case 'conseil':
        return const ArticleCategory(
          id: 'conseils',
          label: 'Conseils',
        );

      case 'guides':
      case 'guide':
        return const ArticleCategory(
          id: 'guides',
          label: 'Guides',
        );

      case 'marche':
        return const ArticleCategory(
          id: 'marche',
          label: 'Marché',
        );

      case 'investissement':
        return const ArticleCategory(
          id: 'investissement',
          label: 'Investissement',
        );

      case 'terrain':
      case 'terrains':
        return const ArticleCategory(
          id: 'terrains',
          label: 'Terrains',
        );

      case 'location':
        return const ArticleCategory(
          id: 'location',
          label: 'Location',
        );

      case 'vente':
        return const ArticleCategory(
          id: 'vente',
          label: 'Vente',
        );

      case 'evenements':
      case 'evenement':
        return const ArticleCategory(
          id: 'evenements',
          label: 'Événements',
        );

      case 'general':
      case '':
        return const ArticleCategory(
          id: 'general',
          label: 'Général',
        );

      default:
        return ArticleCategory(
          id: normalized,
          label: article.category.trim(),
        );
    }
  }

  /// Retourne les catégories réellement présentes dans les articles.
  ///
  /// La catégorie « Toutes les catégories » est toujours placée en premier.
  static List<ArticleCategory> availableCategories(
    List<ArticleItem> articles,
  ) {
    final Map<String, ArticleCategory> categories =
        <String, ArticleCategory>{};

    for (final ArticleItem article in articles) {
      final ArticleCategory category = categoryForArticle(article);
      categories.putIfAbsent(category.id, () => category);
    }

    final List<ArticleCategory> sorted =
        categories.values.toList(growable: false)
          ..sort(
            (ArticleCategory a, ArticleCategory b) =>
                _compareText(a.label, b.label),
          );

    return <ArticleCategory>[
      allCategory,
      ...sorted,
    ];
  }

  // ===========================================================================
  // RECHERCHE
  // ===========================================================================

  /// Normalise un texte pour une recherche insensible à la casse et aux accents.
  static String normalizeSearchText(String value) {
    return _normalize(value);
  }

  /// Indique si un article correspond à la recherche.
  ///
  /// La recherche porte sur :
  /// - le titre ;
  /// - le sous-titre ;
  /// - la description ;
  /// - le contenu ;
  /// - l'auteur ;
  /// - la catégorie ;
  /// - les tags.
  static bool matchesSearch(
    ArticleItem article,
    String query,
  ) {
    final String normalizedQuery = _normalize(query.trim());

    if (normalizedQuery.isEmpty) {
      return true;
    }

    final List<String> searchableValues = <String>[
      article.title,
      article.subtitle ?? '',
      article.description ?? '',
      article.content ?? '',
      article.author ?? '',
      article.category,
      ...article.tags,
    ];

    return searchableValues.any(
      (String value) => _normalize(value).contains(normalizedQuery),
    );
  }

  // ===========================================================================
  // FILTRAGE ET TRI
  // ===========================================================================

  /// Filtre et trie les articles pour l'affichage.
  ///
  /// Seuls les articles publiés sont conservés.
  static List<ArticleItem> apply({
    required List<ArticleItem> articles,
    String query = '',
    String? categoryId,
    ArticlesSortOption sortOption = ArticlesSortOption.newestFirst,
  }) {
    final String? normalizedCategoryId =
        categoryId == null || categoryId == 'all'
            ? null
            : categoryId;

    final List<ArticleItem> result = articles
        .where((ArticleItem article) {
          if (!article.isPublished) {
            return false;
          }

          final bool matchesCategory = normalizedCategoryId == null ||
              categoryForArticle(article).id == normalizedCategoryId;

          return matchesCategory && matchesSearch(article, query);
        })
        .toList(growable: true);

    result.sort(
      (ArticleItem a, ArticleItem b) => _compareArticles(
        a,
        b,
        sortOption,
      ),
    );

    return List<ArticleItem>.unmodifiable(result);
  }

  // ===========================================================================
  // COMPARATEURS
  // ===========================================================================

  static int _compareArticles(
  ArticleItem a,
  ArticleItem b,
  ArticlesSortOption option,
) {
  switch (option) {
    case ArticlesSortOption.titleAscending:
      return _compareText(a.title, b.title);

    case ArticlesSortOption.titleDescending:
      return _compareText(b.title, a.title);

    case ArticlesSortOption.newestFirst:
      return _compareDates(
        a.publishedAt,
        b.publishedAt,
        newestFirst: true,
      );

    case ArticlesSortOption.oldestFirst:
      return _compareDates(
        a.publishedAt,
        b.publishedAt,
        newestFirst: false,
      );

    case ArticlesSortOption.categoryAscending:
      final ArticleCategory categoryA = categoryForArticle(a);
      final ArticleCategory categoryB = categoryForArticle(b);

      final int categoryComparison = _compareText(
        categoryA.label,
        categoryB.label,
      );

      // En cas d'égalité de catégorie, classer les titres par ordre alphabétique.
      if (categoryComparison != 0) {
        return categoryComparison;
      }

      return _compareText(a.title, b.title);
  }
}

  /// Compare les dates sans attribuer de date artificielle aux articles.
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

