import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/layout/app_glass_scaffold.dart';

import 'package:universal_glass_example/features/articles/models/article_item.dart';
import 'package:universal_glass_example/features/articles/providers/article_providers.dart';
import 'package:universal_glass_example/features/articles/utils/articles_filter_sort.dart';
import 'package:universal_glass_example/features/articles/widgets/articles_empty_state.dart';

import 'package:universal_glass_example/features/articles/widgets/articles_toolbar.dart';

import 'articles_page_content.dart';
import 'article_detail_page.dart';

// =============================================================================
// ARTICLES PAGE
// =============================================================================

/// Page centrale des articles de l'application.
///
/// Responsabilités :
/// - charger les articles publiés via Riverpod ;
/// - gérer la recherche ;
/// - gérer les catégories sélectionnées ;
/// - gérer le tri ;
/// - actualiser les données ;
/// - ouvrir le détail d'un article.
///
/// La présentation du contenu est déléguée à ArticlesPageContent.
class ArticlesPage extends ConsumerStatefulWidget {
  const ArticlesPage({super.key});

  @override
  ConsumerState<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends ConsumerState<ArticlesPage> {
  // ===========================================================================
  // STATE
  // ===========================================================================

  late final TextEditingController _searchController;

  String _query = '';

  String _selectedCategoryId = ArticlesFilterSort.allCategory.id;

  ArticlesSortOption _sortOption = ArticlesSortOption.newestFirst;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  // ===========================================================================
// BUILD
// ===========================================================================

@override
Widget build(BuildContext context) {
  final GlassThemeState theme = ref.watch(glassThemeProvider);

  final AsyncValue<List<ArticleItem>> articlesAsync =
      ref.watch(publishedArticlesProvider);

  return articlesAsync.when(
    // -----------------------------------------------------------------------
    // LOADING
    // -----------------------------------------------------------------------
    loading: () {
      return _buildScaffold(
        theme: theme,
        subtitle: 'Chargement des articles...',
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    },

    // -----------------------------------------------------------------------
    // ERROR
    // -----------------------------------------------------------------------
    error: (error, stackTrace) {
      debugPrint('[ArticlesPage] Erreur de chargement : $error');
      debugPrintStack(stackTrace: stackTrace);

      return _buildScaffold(
        theme: theme,
        subtitle: 'Impossible de charger les articles',
        child: ArticlesEmptyState.error(
          onRefresh: _refreshArticles,
        ),
      );
    },

    // -----------------------------------------------------------------------
    // DATA
    // -----------------------------------------------------------------------
    data: (articles) {
      final List<ArticleCategory> categories =
          ArticlesFilterSort.availableCategories(articles);

      // Vérifie que la catégorie sélectionnée existe toujours.
      final String effectiveCategoryId = categories.any(
        (ArticleCategory category) =>
            category.id == _selectedCategoryId,
      )
          ? _selectedCategoryId
          : ArticlesFilterSort.allCategory.id;

      // Recherche, filtrage et tri centralisés.
      final List<ArticleItem> visibleArticles =
          ArticlesFilterSort.apply(
        articles: articles,
        query: _query,
        categoryId: effectiveCategoryId,
        sortOption: _sortOption,
      );

      final bool hasActiveFilters =
          _hasActiveFilters(effectiveCategoryId);

      // ---------------------------------------------------------------------
      // SUBTITLE
      // ---------------------------------------------------------------------

      final String subtitle;

      if (articles.isEmpty) {
        subtitle = 'Découvrez nos publications';
      } else if (hasActiveFilters) {
        subtitle = '${visibleArticles.length} résultat'
            '${visibleArticles.length > 1 ? 's' : ''} '
            'sur ${articles.length} article'
            '${articles.length > 1 ? 's' : ''}';
      } else {
        subtitle = '${articles.length} article'
            '${articles.length > 1 ? 's' : ''} publié'
            '${articles.length > 1 ? 's' : ''}';
      }

      return _buildScaffold(
        theme: theme,
        subtitle: subtitle,
        child: ArticlesPageContent(
          articles: visibleArticles,
          totalCount: articles.length,

          // La toolbar est masquée lorsqu'aucun article n'existe.
          toolbar: articles.isEmpty
              ? null
              : ArticlesToolbar(
                  searchController: _searchController,
                  query: _query,
                  suggestions: _buildSuggestions(articles),
                  sortOption: _sortOption,
                  onQueryChanged: _onQueryChanged,
                  onSortChanged: _onSortChanged,
                  onReset: _resetFilters,
                  totalCount: articles.length,
                  resultCount: visibleArticles.length,
                ),

          categories: categories,
          selectedCategoryId: effectiveCategoryId,
          onCategoryChanged: _onCategoryChanged,
          onReset: _resetFilters,
          onRefresh: _refreshArticles,
          onOpen: _openArticle,
        ),
      );
    },
  );
}

  // ===========================================================================
  // SCAFFOLD
  // ===========================================================================

  Widget _buildScaffold({
    required GlassThemeState theme,
    required String subtitle,
    required Widget child,
  }) {
    return AppGlassScaffold(
      title: 'Articles',
      subtitle: subtitle,
      showLogo: false,
      showBackButton: true,
      appBarEnabled: true,

      includeAppBarSpacing: false,

      // -----------------------------------------------------------------------
      // MOBILE MENU
      // -----------------------------------------------------------------------

       mobileActionsBreakpoint: 700,

      mobileMenuBackgroundOpacity: 1,
      mobileMenuBorderRadius: 5,
      mobileMenuElevation: 12,
      mobileMenuPadding: const EdgeInsets.all(8),
      mobileMenuGradient: null,
      mobileMenuGlassStyle: theme.glassStyle,
      mobileMenuDisableBackdropEffects: true,
      mobileMenuDisableShadow: false,

      // -----------------------------------------------------------------------
      // SIDEBAR MENU
      // -----------------------------------------------------------------------

      sidebarMenuConfig: GlassMenuConfig(
        type: GlassMenuType.sidebar,
        width: 300,
        maxWidth: 360,
        glassStyle: theme.glassStyle,
        backgroundColor: null,
        gradient: null,
        borderRadius: 0,
        elevation: 12,
        enableAnimation: true,
        closeOnItemTap: true,
        closeOnOutsideTap: true,
        disableBackdropEffects: true,
        disableShadow: false,
      ),

      // Le contenu gère son propre défilement.
      enableScroll: false,
      maxWidth: 1200,
      child: child,
    );
  }

  // ===========================================================================
  // SUGGESTIONS
  // ===========================================================================

  /// Retourne les titres disponibles pour les suggestions de recherche.
  List<String> _buildSuggestions(List<ArticleItem> articles) {
    return articles
        .map((ArticleItem article) => article.title.trim())
        .where((String title) => title.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  // ===========================================================================
  // FILTERS
  // ===========================================================================

  /// Indique si au moins un filtre ou un tri particulier est actif.
  bool _hasActiveFilters(String effectiveCategoryId) {
    return _query.trim().isNotEmpty ||
        effectiveCategoryId != ArticlesFilterSort.allCategory.id ||
        _sortOption != ArticlesSortOption.newestFirst;
  }

  /// Modifie la recherche.
  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  /// Modifie la catégorie sélectionnée.
  void _onCategoryChanged(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
  }

  /// Modifie le mode de tri.
  void _onSortChanged(ArticlesSortOption option) {
    setState(() {
      _sortOption = option;
    });
  }

  /// Réinitialise la recherche, les catégories et le tri.
  ///
  /// Cette opération ne modifie pas les articles enregistrés.
  void _resetFilters() {
    _searchController.clear();

    setState(() {
      _query = '';
      _selectedCategoryId = ArticlesFilterSort.allCategory.id;
      _sortOption = ArticlesSortOption.newestFirst;
    });
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  /// Ouvre le détail de l'article sélectionné.
  void _openArticle(ArticleItem article) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailPage(
          article: article,
        ),
      ),
    );
  }

  // ===========================================================================
  // REFRESH
  // ===========================================================================

  /// Recharge les articles depuis le provider.
  void _refreshArticles() {
    ref.invalidate(articlesProvider);
  }
}