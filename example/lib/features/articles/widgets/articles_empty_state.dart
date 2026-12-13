import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// ARTICLES EMPTY STATE
/// ============================================================================
///
/// Présentation des différents états de la fonctionnalité Articles.
///
/// Les composants visuels sont délégués à GlassResultState afin de conserver
/// une présentation homogène dans toute l'application.
///
/// Responsabilités :
/// - afficher l'absence d'articles publiés ;
/// - afficher une recherche sans résultat ;
/// - afficher une erreur de chargement.
///
/// La présentation générique reste centralisée dans Universal Glass.
class ArticlesEmptyState {
  ArticlesEmptyState._();

  // ===========================================================================
  // EMPTY STATE
  // ===========================================================================

  /// État affiché lorsqu'aucun article n'est publié.
  ///
  /// Présente une illustration, un message informatif, un conseil
  /// complémentaire et une action d'actualisation.
  static Widget empty({
    required VoidCallback onRefresh,
    double spacing = 24,
  }) {
    return GlassResultState(
      icon: Icons.article_outlined,
      title: 'Aucun article disponible',
      message:
          'Les articles publiés apparaîtront ici dès '
          'qu’ils seront disponibles.',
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
                    'Consultez régulièrement cette rubrique '
                    'pour découvrir nos publications.',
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
      actionLabel: 'Actualiser',
      actionIcon: Icons.refresh_rounded,
      onAction: onRefresh,
    );
  }

  // ===========================================================================
  // NO RESULTS STATE
  // ===========================================================================

  /// État affiché lorsque des articles existent mais qu'aucun ne correspond
  /// à la recherche ou aux filtres sélectionnés.
  static Widget noResults({
    required VoidCallback onReset,
  }) {
    return GlassResultState(
      icon: Icons.search_off_rounded,
      title: 'Aucun résultat',
      message:
          'Aucun article ne correspond à votre recherche '
          'ou aux filtres sélectionnés.',
      actionLabel: 'Réinitialiser les filtres',
      actionIcon: Icons.refresh_rounded,
      onAction: onReset,
    );
  }

  // ===========================================================================
  // ERROR STATE
  // ===========================================================================

  /// État affiché lorsque le chargement des articles échoue.
  static Widget error({
    required VoidCallback onRefresh,
  }) {
    return Builder(
      builder: (context) {
        return GlassResultState(
          icon: Icons.cloud_off_rounded,
          iconColor: Theme.of(context).colorScheme.error,
          iconContainerSize: 64,
          iconSize: 36,
          spacing: 16,
          maxWidth: 440,
          title: 'Chargement impossible',
          message:
              'Vérifie le fichier assets/json/articles.json et sa '
              'déclaration dans example/pubspec.yaml, puis réessaie.',
          actionLabel: 'Réessayer',
          actionIcon: Icons.refresh_rounded,
          onAction: onRefresh,
        );
      },
    );
  }
}