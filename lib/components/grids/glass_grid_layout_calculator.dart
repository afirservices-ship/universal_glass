/// ============================================================================
/// GLASS GRID LAYOUT CALCULATOR
/// ============================================================================
///
/// Responsable des calculs de largeur et de colonnes utilisés par
/// GlassResponsiveGrid.
///
/// Cette classe :
/// - détermine la largeur disponible ;
/// - sécurise le nombre de colonnes demandé ;
/// - réduit le nombre de colonnes si nécessaire ;
/// - calcule la largeur des cellules ;
/// - limite les largeurs fixes à l'espace disponible.
///
/// Elle ne modifie aucun état global.
///
/// ============================================================================
class GlassGridLayoutCalculator {
  const GlassGridLayoutCalculator({
    this.spacing = 16.0,
    this.minItemWidth = 140.0,
  });

  /// Espacement horizontal entre les éléments.
  final double spacing;

  /// Largeur minimale souhaitée pour une cellule.
  final double minItemWidth;

  // ==========================================================================
  // LARGEUR DISPONIBLE
  // ==========================================================================

  /// Détermine une largeur utilisable à partir des contraintes locales.
  ///
  /// Si la largeur locale est indéfinie, utilise la largeur de secours fournie.
  /// Si aucune largeur valide n'est disponible, retourne 500.
  double resolveAvailableWidth({
    required double maxWidth,
    required double fallbackWidth,
  }) {
    if (maxWidth.isFinite && maxWidth > 0.0) {
      return maxWidth;
    }

    if (fallbackWidth.isFinite && fallbackWidth > 0.0) {
      return fallbackWidth;
    }

    return 500.0;
  }

  // ==========================================================================
  // COLONNES DEMANDÉES
  // ==========================================================================

  /// Sécurise le nombre de colonnes demandé.
  ///
  /// Le nombre est toujours compris entre 1 et 100.
  int resolveRequestedColumns(int value) {
    return value.clamp(1, 100).toInt();
  }

  // ==========================================================================
  // COLONNES EFFECTIVES
  // ==========================================================================

  /// Calcule le nombre de colonnes réellement utilisables.
  ///
  /// Le nombre de colonnes est limité :
  /// - au nombre d'éléments ;
  /// - à la largeur disponible ;
  /// - à la largeur minimale souhaitée par cellule.
  ///
  /// Le calcul conserve au moins une colonne dès lors que cette méthode
  /// est appelée avec un nombre d'éléments positif.
  int resolveEffectiveColumns({
    required double availableWidth,
    required int requestedColumns,
    required int itemCount,
  }) {
    if (itemCount <= 0) {
      return 1;
    }

    int columns = resolveRequestedColumns(requestedColumns);

    if (columns > itemCount) {
      columns = itemCount;
    }

    if (columns <= 1) {
      return 1;
    }

    while (columns > 1) {
      final double totalSpacing = spacing * (columns - 1);

      final double itemWidth =
          (availableWidth - totalSpacing) / columns;

      if (itemWidth >= minItemWidth && itemWidth > 0.0) {
        return columns;
      }

      columns--;
    }

    return 1;
  }

  // ==========================================================================
  // LARGEUR DES CELLULES
  // ==========================================================================

  /// Calcule la largeur d'une cellule en fonction du nombre de colonnes.
  double resolveItemWidth({
    required double availableWidth,
    required int columns,
  }) {
    if (columns <= 1) {
      return availableWidth;
    }

    final double totalSpacing = spacing * (columns - 1);
    final double width = availableWidth - totalSpacing;

    if (width <= 0.0) {
      return availableWidth;
    }

    return width / columns;
  }

  // ==========================================================================
  // LARGEUR FIXE
  // ==========================================================================

  /// Limite une largeur fixe à la largeur disponible.
  double resolveFixedWidth({
    required double requestedWidth,
    required double availableWidth,
  }) {
    if (!requestedWidth.isFinite || requestedWidth <= 0.0) {
      return availableWidth;
    }

    if (!availableWidth.isFinite || availableWidth <= 0.0) {
      return requestedWidth;
    }

    return requestedWidth.clamp(0.0, availableWidth).toDouble();
  }
}