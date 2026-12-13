
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';
import 'package:universal_glass_example/features/favorites/widgets/favorite_tile.dart';
import 'package:universal_glass_example/features/favorites/widgets/favorites_empty_state.dart';

// =============================================================================
// FAVORITES PAGE CONTENT
// =============================================================================

/// Contenu responsive de la page des favoris.
///
/// Responsabilités :
/// - afficher l'état vide lorsque aucun favori n'est enregistré ;
/// - afficher la barre d'outils au-dessus des résultats ;
/// - présenter les favoris sous forme de liste ou de grille ;
/// - afficher un état distinct lorsque la recherche ne retourne aucun résultat ;
/// - déléguer l'ouverture et la suppression des favoris à la page parente.
///
/// La gestion des filtres, de la navigation et de la persistance reste
/// entièrement à la charge de FavoritesPage.
///
/// La barre d'outils reste fixe au-dessus de la zone de défilement.
/// Seuls les résultats défilent.
class FavoritesPageContent extends StatelessWidget {
  const FavoritesPageContent({
    super.key,
    required this.favorites,
    required this.totalCount,
    required this.toolbar,
    required this.onReset,
    required this.onOpen,
    required this.onRemove,
  });

  // ===========================================================================
  // PARAMETERS
  // ===========================================================================

  /// Favoris correspondant aux critères de recherche et de filtrage.
  final List<FavoriteItem> favorites;

  /// Nombre total de favoris enregistrés, avant filtrage.
  final int totalCount;

  /// Barre d'outils facultative.
  final Widget? toolbar;

  /// Réinitialisation des filtres.
  final VoidCallback onReset;

  /// Ouverture d'un favori.
  final ValueChanged<FavoriteItem> onOpen;

  /// Suppression d'un favori.
  final ValueChanged<FavoriteItem> onRemove;

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext layout = context.glassLayout;

    // -------------------------------------------------------------------------
    // EMPTY STATE
    // -------------------------------------------------------------------------
    // Aucun favori n'est enregistré.
    //
    // On distingue cette situation d'une recherche sans résultat :
    // dans ce cas, il n'y a ni barre d'outils ni filtres à réinitialiser.
    if (totalCount == 0) {
      return FavoritesEmptyState.empty(
        spacing: layout.spacing(24),
      );
    }

    // -------------------------------------------------------------------------
    // RESPONSIVE CONTENT
    // -------------------------------------------------------------------------
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;

        final double horizontalPadding = width < 400 ? 12 : 16;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // -----------------------------------------------------------------
            // TOOLBAR
            // -----------------------------------------------------------------
            // La barre d'outils reste en dehors de la zone de défilement.
            if (toolbar != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  8,
                ),
                child: toolbar!,
              ),

            // -----------------------------------------------------------------
            // RESULTS
            // -----------------------------------------------------------------
            // La liste ou la grille occupe l'espace vertical restant.
            Expanded(
              child: favorites.isEmpty
                  ? FavoritesEmptyState.noResults(
                      onReset: onReset,
                    )
                  : _buildResults(width: width),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // RESULTS
  // ===========================================================================

  /// Construit la liste ou la grille selon la largeur disponible.
  Widget _buildResults({
    required double width,
  }) {
    final int columns;

    if (width >= 1100) {
      columns = 3;
    } else if (width >= 700) {
      columns = 2;
    } else {
      columns = 1;
    }

    final double horizontalPadding = width < 400 ? 12 : 16;
    final double verticalPadding = width < 400 ? 12 : 16;
    final double spacing = width < 400 ? 10 : 14;

    final EdgeInsets padding = EdgeInsets.fromLTRB(
      horizontalPadding,
      verticalPadding,
      horizontalPadding,
      24,
    );

    // -------------------------------------------------------------------------
    // LIST LAYOUT
    // -------------------------------------------------------------------------
    if (columns == 1) {
      return ListView.separated(
        padding: padding,
        itemCount: favorites.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (BuildContext context, int index) {
          final FavoriteItem item = favorites[index];

          return SizedBox(
            height: 168,
            width: double.infinity,
            child: FavoriteTile(
              item: item,
              onTap: () => onOpen(item),
              onRemove: () => onRemove(item),
            ),
          );
        },
      );
    }

    // -------------------------------------------------------------------------
    // GRID LAYOUT
    // -------------------------------------------------------------------------
    return GridView.builder(
      padding: padding,
      itemCount: favorites.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,

        // Hauteur contrôlée pour éviter les contraintes verticales
        // problématiques avec GenericCard.
        mainAxisExtent: width >= 1100 ? 174 : 168,
      ),
      itemBuilder: (BuildContext context, int index) {
        final FavoriteItem item = favorites[index];

        return FavoriteTile(
          item: item,
          onTap: () => onOpen(item),
          onRemove: () => onRemove(item),
        );
      },
    );
  }
}

