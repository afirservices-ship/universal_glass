import 'package:flutter/material.dart';

import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/components/grids/glass_responsive_grid.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

/// ============================================================================
/// GLASS FORM ACTIONS
/// ============================================================================
///
/// Zone d'actions responsive pour [GlassForm].
///
/// Cette classe utilise [GlassResponsiveGrid] afin de conserver une
/// disposition cohérente avec les autres composants Glass.
///
/// ---------------------------------------------------------------------------
/// RESPONSIVE
/// ---------------------------------------------------------------------------
///
/// Les colonnes s'adaptent automatiquement au nombre d'actions fournies
/// afin d'éviter l'alignement vertical par défaut sur mobile, sauf si
/// explicitement redéfinies.
///
/// ---------------------------------------------------------------------------
/// LARGEUR DES ACTIONS
/// ---------------------------------------------------------------------------
///
/// La stratégie de largeur est exposée via [itemWidth].
///
/// Cela permet à l'appelant de contrôler directement la manière dont les
/// enfants sont contraints par [GlassResponsiveGrid].
///
/// Exemples :
///
/// ```dart
/// GlassFormActions(
///   itemWidth: GlassGridItemWidth.content,
///   children: [...],
/// )
/// ```
///
/// ```dart
/// GlassFormActions(
///   itemWidth: GlassGridItemWidth.fill,
///   children: [...],
/// )
/// ```
///
/// ```dart
/// GlassFormActions(
///   itemWidth: GlassGridItemWidth.fixed(250),
///   children: [...],
/// )
/// ```
///
/// Le composant ne tente donc pas de recalculer ou d'imposer la largeur
/// réelle des enfants.
///
/// ---------------------------------------------------------------------------
/// EXPANSION
/// ---------------------------------------------------------------------------
///
/// [expandItems] est également exposé afin de permettre à l'appelant de
/// contrôler si les enfants doivent être étendus à la largeur calculée par
/// la grille.
///
/// ============================================================================

class GlassFormActions extends StatelessWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  /// Actions à afficher.
  final List<Widget> children;

  /// Espacement horizontal entre les actions.
  final double spacing;

  /// Espacement vertical entre les lignes d'actions.
  final double runSpacing;

  /// Padding externe de la zone d'actions.
  final EdgeInsetsGeometry padding;

  /// Stratégie de largeur appliquée par [GlassResponsiveGrid].
  final GlassGridItemWidth itemWidth;

  /// Indique si la grille doit étendre les enfants à la largeur calculée.
  final bool expandItems;

  /// Alignement horizontal du bloc d'actions.
  ///
  /// Par défaut [Alignment.centerLeft] idéal pour l'agencement d'un Formulaire.
  final AlignmentGeometry alignment;

  /// Nombre maximum de colonnes sur mobile.
  final int? mobileColumns;

  /// Nombre maximum de colonnes sur tablette.
  final int? tabletColumns;

  /// Nombre maximum de colonnes sur desktop.
  final int? desktopColumns;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassFormActions({
    super.key,
    required this.children,
    this.spacing = 10,
    this.runSpacing = 8,
    this.padding = EdgeInsets.zero,
    this.itemWidth = GlassGridItemWidth.content,
    this.expandItems = true,
    this.alignment = Alignment
        .centerLeft, // ← Aligné par défaut à gauche pour les formulaires
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final int actionCount = children.length;

    if (actionCount == 0) {
      return const SizedBox.shrink();
    }

    // ------------------------------------------------------------------------
    // CALCUL ET ADAPTATION DYNAMIQUE DES COLONNES
    // ------------------------------------------------------------------------
    final int effectiveMobileColumns = mobileColumns ?? actionCount.clamp(1, 2);
    final int effectiveTabletColumns = tabletColumns ?? actionCount.clamp(1, 2);
    final int effectiveDesktopColumns =
        desktopColumns ?? actionCount.clamp(1, 4);

    return Padding(
      padding: padding,
      child: Align(
        alignment: alignment,
        child: GlassResponsiveGrid(
          spacing: glass.spacing(spacing),
          runSpacing: glass.spacing(runSpacing),
          mobileColumns: effectiveMobileColumns,
          tabletColumns: effectiveTabletColumns,
          desktopColumns: effectiveDesktopColumns,
          itemWidth: itemWidth,
          expandItems: expandItems,
          children: children,
        ),
      ),
    );
  }
}
