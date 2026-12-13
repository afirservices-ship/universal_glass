
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// FAVORITES EMPTY STATE
/// ============================================================================
///
/// Présentation des différents états de la fonctionnalité Favoris.
///
/// Les composants visuels sont délégués à GlassResultState afin de conserver
/// une présentation homogène dans toute l'application.
///
/// Responsabilités :
/// - afficher l'absence de favoris enregistrés ;
/// - afficher une recherche sans résultat ;
/// - afficher une erreur de chargement.
///
/// La présentation générique reste centralisée dans Universal Glass.
class FavoritesEmptyState {
  FavoritesEmptyState._();

  // ===========================================================================
  // EMPTY STATE
  // ===========================================================================

  /// État affiché lorsque l'utilisateur n'a enregistré aucun favori.
  ///
  /// Présente une illustration, un message informatif et un conseil
  /// complémentaire pour expliquer comment ajouter un favori.
  static Widget empty({
    double spacing = 24,
  }) {
    return GlassResultState(
      icon: Icons.favorite_border_rounded,
      title: 'Aucun favori pour le moment',
      message:
          'Enregistrez les éléments qui vous intéressent '
          'pour les retrouver rapidement ici.',
      iconContainerSize: 112,
      iconSize: 52,
      spacing: spacing,
      padding: const EdgeInsets.all(24),
      supportingContent: Builder(
        builder: (context) {
          final glass = GlassLayoutScope.maybeOf(context);
          final theme = Theme.of(context);

          final Color accent =
              glass?.palette.accent ?? theme.colorScheme.primary;

          final Color surface =
              glass?.palette.surface ??
              theme.colorScheme.surfaceContainerHighest;

          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: surface.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 20,
                  color: accent,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Appuyez sur le cœur d’un élément '
                    'pour le conserver dans vos favoris.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // NO RESULTS STATE
  // ===========================================================================

  /// État affiché lorsque des favoris existent mais qu'aucun ne correspond
  /// à la recherche ou aux filtres sélectionnés.
  static Widget noResults({
    required VoidCallback onReset,
  }) {
    return GlassResultState(
      icon: Icons.search_off_rounded,
      title: 'Aucun résultat',
      message:
          'Aucun favori ne correspond à votre recherche '
          'ou aux filtres sélectionnés.',
      actionLabel: 'Réinitialiser les filtres',
      actionIcon: Icons.refresh_rounded,
      onAction: onReset,
    );
  }

  // ===========================================================================
  // ERROR STATE
  // ===========================================================================

  /// État affiché lorsque le chargement des favoris échoue.
  static Widget error({
    required VoidCallback onRefresh,
  }) {
    return Builder(
      builder: (context) {
        return GlassResultState(
          icon: Icons.favorite_outline_rounded,
          iconColor: Theme.of(context).colorScheme.error,
          iconContainerSize: 64,
          iconSize: 36,
          spacing: 16,
          maxWidth: 440,
          title: 'Chargement impossible',
          message:
              'Impossible de charger vos favoris. '
              'Vérifiez votre stockage local, puis réessayez.',
          actionLabel: 'Réessayer',
          actionIcon: Icons.refresh_rounded,
          onAction: onRefresh,
        );
      },
    );
  }
}

