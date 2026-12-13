import 'package:flutter/material.dart';

import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/components/grids/glass_grid_layout_calculator.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

/// ============================================================================
/// GLASS RESPONSIVE GRID
/// ============================================================================
///
/// Grille responsive basée sur le contexte de layout Glass.
///
/// Responsabilités :
/// - déterminer le nombre de colonnes de cette grille ;
/// - utiliser les breakpoints définis par [GlassLayoutContext] ;
/// - déléguer les calculs de largeur à [GlassGridLayoutCalculator] ;
/// - distribuer les widgets dans un [Wrap] ;
/// - permettre à chaque instance de définir ses propres colonnes ;
/// - adapter le nombre de colonnes au nombre d'éléments ;
/// - contrôler la largeur des éléments via [GlassGridItemWidth].
///
/// Les breakpoints proviennent de [GlassDisplaySettings] via
/// [GlassLayoutContext].
///
/// Les colonnes restent configurables par grille.
///
/// Valeurs par défaut :
/// - mobile : 1 colonne ;
/// - tablette : 2 colonnes ;
/// - desktop : 4 colonnes.
///
/// ============================================================================

class GlassResponsiveGrid extends StatelessWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  /// Widgets à afficher dans la grille.
  final List<Widget> children;

  /// Espacement horizontal entre les éléments.
  final double spacing;

  /// Espacement vertical entre les lignes.
  final double runSpacing;

  /// Nombre de colonnes sur mobile.
  ///
  /// Défaut : 1.
  final int mobileColumns;

  /// Nombre de colonnes sur tablette.
  ///
  /// Défaut : 2.
  final int tabletColumns;

  /// Nombre de colonnes sur desktop.
  ///
  /// Défaut : 4.
  final int desktopColumns;

  /// Contrôle le comportement des éléments en mode [GlassGridItemWidth.content].
  ///
  /// Lorsque [itemWidth] vaut [GlassGridItemWidth.content] :
  ///
  /// - true : l'élément peut utiliser la largeur de sa cellule ;
  /// - false : l'enfant conserve ses contraintes naturelles.
  ///
  /// Pour les modes equal, fill et fixed, la stratégie [itemWidth]
  /// reste prioritaire.
  ///
  /// Cette propriété est conservée pour assurer la compatibilité
  /// avec l'API existante.
  final bool expandItems;

  /// Définit comment les éléments occupent leur cellule.
  ///
  /// Modes disponibles :
  ///
  /// ```dart
  /// GlassGridItemWidth.content
  /// GlassGridItemWidth.equal
  /// GlassGridItemWidth.fill
  /// GlassGridItemWidth.fixed(150)
  /// GlassGridItemWidth.fixed(200)
  /// ```
  ///
  /// Défaut : [GlassGridItemWidth.equal].
  final GlassGridItemWidth itemWidth;

  /// Largeur minimale qu'une cellule doit conserver.
  ///
  /// Si la largeur calculée par colonne est inférieure à cette valeur,
  /// le nombre de colonnes est automatiquement réduit.
  ///
  /// Défaut : 140.0.
  final double minItemWidth;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.expandItems = true,
    this.itemWidth = GlassGridItemWidth.equal,
    this.minItemWidth = 140.0,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext layout = GlassLayoutScope.of(context);

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    // Le calculateur est configuré avec les mêmes valeurs que la grille.
    //
    // Cela garantit que le calcul des colonnes utilise le même espacement
    // et la même largeur minimale que le rendu du Wrap.
    final GlassGridLayoutCalculator calculator = GlassGridLayoutCalculator(
      spacing: spacing,
      minItemWidth: minItemWidth,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // --------------------------------------------------------------------
        // LARGEUR DISPONIBLE
        // --------------------------------------------------------------------

        final double availableWidth = calculator.resolveAvailableWidth(
          maxWidth: constraints.maxWidth,
          fallbackWidth: layout.effectiveMaxWidth,
        );

        // --------------------------------------------------------------------
        // COLONNES DEMANDÉES
        // --------------------------------------------------------------------

        final int requestedColumns = _resolveColumns(layout, calculator);

        // --------------------------------------------------------------------
        // COLONNES EFFECTIVES
        // --------------------------------------------------------------------

        final int columns = calculator.resolveEffectiveColumns(
          availableWidth: availableWidth,
          requestedColumns: requestedColumns,
          itemCount: children.length,
        );

        // --------------------------------------------------------------------
        // LARGEUR DES CELLULES
        // --------------------------------------------------------------------

        final double cellWidth = calculator.resolveItemWidth(
          availableWidth: availableWidth,
          columns: columns,
        );

        // --------------------------------------------------------------------
        // WRAP
        // --------------------------------------------------------------------

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            for (final Widget child in children)
              _buildItem(
                child: child,
                width: cellWidth,
                availableWidth: availableWidth,
                calculator: calculator,
              ),
          ],
        );
      },
    );
  }

  // ==========================================================================
  // ITEM
  // ==========================================================================

  Widget _buildItem({
    required Widget child,
    required double width,
    required double availableWidth,
    required GlassGridLayoutCalculator calculator,
  }) {
    // ------------------------------------------------------------------------
    // CONTENT
    // ------------------------------------------------------------------------
    //
    // L'enfant conserve sa largeur naturelle.
    //
    // expandItems permet de limiter ou non sa largeur à celle de la cellule.
    //
    // IntrinsicWidth est conservé pour préserver le comportement existant.

    if (itemWidth.isContent) {
      if (!expandItems) {
        return Align(
          alignment: Alignment.centerLeft,
          child: IntrinsicWidth(child: child),
        );
      }

      return ConstrainedBox(
        constraints: BoxConstraints(minWidth: 0, maxWidth: width),
        child: Align(
          alignment: Alignment.centerLeft,
          child: IntrinsicWidth(child: child),
        ),
      );
    }

    // ------------------------------------------------------------------------
    // EQUAL
    // ------------------------------------------------------------------------
    //
    // Chaque élément reçoit la largeur de sa cellule.

    if (itemWidth.isEqual) {
      return SizedBox(width: width, child: child);
    }

    // ------------------------------------------------------------------------
    // FILL
    // ------------------------------------------------------------------------
    //
    // L'enfant reçoit une contrainte de largeur stricte.
    //
    // expandItems ne neutralise pas ce mode.

    if (itemWidth.isFill) {
      return ConstrainedBox(
        constraints: BoxConstraints.tightFor(width: width),
        child: child,
      );
    }

    // ------------------------------------------------------------------------
    // FIXED
    // ------------------------------------------------------------------------
    //
    // La largeur demandée est limitée à la largeur disponible.
    //
    // Le calcul est délégué à GlassGridLayoutCalculator.

    if (itemWidth.isFixed) {
      final double? requestedWidth = itemWidth.fixedWidth;

      if (requestedWidth != null) {
        final double safeWidth = calculator.resolveFixedWidth(
          requestedWidth: requestedWidth,
          availableWidth: availableWidth,
        );

        return SizedBox(width: safeWidth, child: child);
      }
    }

    // ------------------------------------------------------------------------
    // FALLBACK
    // ------------------------------------------------------------------------

    return child;
  }

  // ==========================================================================
  // COLONNES DEMANDÉES
  // ==========================================================================

  /// Retourne la configuration de colonnes de cette instance.
  ///
  /// Les catégories d'écran proviennent exclusivement de
  /// [GlassLayoutContext].
  ///
  /// La validation du nombre de colonnes est déléguée au calculateur.
  int _resolveColumns(
    GlassLayoutContext layout,
    GlassGridLayoutCalculator calculator,
  ) {
    if (layout.isLargeDesktop || layout.isDesktop) {
      return calculator.resolveRequestedColumns(desktopColumns);
    }

    if (layout.isTablet) {
      return calculator.resolveRequestedColumns(tabletColumns);
    }

    return calculator.resolveRequestedColumns(mobileColumns);
  }
}
