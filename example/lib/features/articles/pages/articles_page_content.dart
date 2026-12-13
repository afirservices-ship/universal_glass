import 'package:flutter/material.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/features/articles/models/article_item.dart';
import 'package:universal_glass_example/features/articles/utils/articles_filter_sort.dart';

import 'package:universal_glass_example/features/articles/widgets/article_card.dart';
import 'package:universal_glass_example/features/articles/widgets/articles_empty_state.dart';
import 'package:universal_glass_example/features/articles/widgets/articles_filter_chips.dart';
import 'package:universal_glass_example/features/articles/widgets/articles_toolbar.dart';

// =============================================================================
// ARTICLES PAGE CONTENT
// =============================================================================

/// Contenu principal de la page des articles.
///
/// Responsabilités :
/// - afficher la barre d'outils lorsqu'elle est disponible ;
/// - afficher les filtres par catégorie ;
/// - afficher les articles sous forme de liste ou de grille ;
/// - afficher les états vide et sans résultat.
///
/// La gestion des données, de la recherche, du tri et de la navigation
/// reste centralisée dans ArticlesPage.
class ArticlesPageContent extends StatelessWidget {
  const ArticlesPageContent({
    super.key,
    required this.articles,
    required this.totalCount,
    required this.toolbar,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
    required this.onReset,
    required this.onRefresh,
    required this.onOpen,
  });

  // ===========================================================================
  // PARAMETERS
  // ===========================================================================

  /// Articles après application des filtres et du tri.
  final List<ArticleItem> articles;

  /// Nombre total d'articles avant filtrage.
  final int totalCount;

  /// Barre d'outils.
  ///
  /// Peut être absente lorsqu'aucun article n'est disponible.
  final ArticlesToolbar? toolbar;

  /// Catégories disponibles.
  final List<ArticleCategory> categories;

  /// Identifiant de la catégorie sélectionnée.
  final String selectedCategoryId;

  /// Callback de changement de catégorie.
  final ValueChanged<String> onCategoryChanged;

  /// Callback de réinitialisation des filtres.
  final VoidCallback onReset;

  /// Callback d'actualisation des articles.
  final VoidCallback onRefresh;

  /// Callback d'ouverture du détail d'un article.
  final ValueChanged<ArticleItem> onOpen;

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final layout = GlassLayoutScope.maybeOf(context);

    // -------------------------------------------------------------------------
    // EMPTY STATE
    // -------------------------------------------------------------------------

    if (totalCount == 0) {
      return ArticlesEmptyState.empty(
        spacing: layout?.spacing(24) ?? 24,
        onRefresh: onRefresh,
      );
    }

    // -------------------------------------------------------------------------
    // CONTENT
    // -------------------------------------------------------------------------

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        final double horizontalPadding = width < 400 ? 12 : 16;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ----------------------------------------------------------------
              // TOOLBAR
              // ----------------------------------------------------------------

              if (toolbar != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: toolbar!,
                ),

              // ----------------------------------------------------------------
              // CATEGORY FILTERS
              // ----------------------------------------------------------------

              _buildCategoryFilters(),

              const SizedBox(height: 12),

              // ----------------------------------------------------------------
              // RESULTS
              // ----------------------------------------------------------------

              Expanded(
                child: articles.isEmpty
                    ? ArticlesEmptyState.noResults(
                        onReset: onReset,
                      )
                    : _buildResults(width: width),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // CATEGORY FILTERS
  // ===========================================================================

  Widget _buildCategoryFilters() {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<String> categoryLabels = categories
        .map((category) => category.label)
        .toList(growable: false);

    // Retrouve le libellé correspondant à l'identifiant sélectionné.
    final ArticleCategory? selectedCategory = categories
        .where(
          (category) => category.id == selectedCategoryId,
        )
        .firstOrNull;

    final String selectedLabel =
        selectedCategory?.label ?? categories.first.label;

    return ArticlesFilterChips(
      categories: categoryLabels,
      selectedCategory: selectedLabel,
      onCategoryChanged: (label) {
        final ArticleCategory? category = categories
            .where(
              (item) => item.label == label,
            )
            .firstOrNull;

        if (category != null) {
          onCategoryChanged(category.id);
        }
      },
    );
  }

  // ===========================================================================
  // RESULTS
  // ===========================================================================

  Widget _buildResults({
    required double width,
  }) {
    final bool isMobile = width < 700;

    final int columns = width >= 1100
        ? 3
        : width >= 700
            ? 2
            : 1;

    // -------------------------------------------------------------------------
    // MOBILE LIST
    // -------------------------------------------------------------------------

    if (isMobile) {
      return ListView.separated(
        padding: const EdgeInsets.only(
          top: 12,
          bottom: 16,
        ),
        itemCount: articles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final ArticleItem article = articles[index];

          return SizedBox(
            height: 168,
            child: ArticleCard(
              article: article,
              onTap: () => onOpen(article),
            ),
          );
        },
      );
    }

    // -------------------------------------------------------------------------
    // TABLET / DESKTOP GRID
    // -------------------------------------------------------------------------

    return GridView.builder(
      padding: const EdgeInsets.only(
        top: 12,
        bottom: 16,
      ),
      itemCount: articles.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: width >= 1100 ? 174 : 168,
      ),
      itemBuilder: (context, index) {
        final ArticleItem article = articles[index];

        return ArticleCard(
          article: article,
          onTap: () => onOpen(article),
        );
      },
    );
  }
}