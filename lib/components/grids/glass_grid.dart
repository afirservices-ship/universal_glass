import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_scope.dart';

import 'glass_grid_config.dart';
import 'glass_grid_delegate.dart';
import 'glass_grid_item.dart';

/// Grille générique, responsive et automatiquement dimensionnée.
///
/// Exemple :
///
/// ```dart
/// GlassGrid(
///   children: [
///     GlassCard(child: ...),
///     GlassCard(child: ...),
///     GlassCard(child: ...),
///   ],
/// )
/// ```
///
/// La grille calcule automatiquement le nombre de colonnes en fonction
/// de la largeur disponible.
///
/// Un override local peut être appliqué :
///
/// ```dart
/// GlassGrid(
///   columns: 5,
///   children: [...],
/// )
/// ```
///
/// Cet override ne modifie jamais la configuration globale de Glass.
class GlassGrid extends StatelessWidget {
  const GlassGrid({
    super.key,
    required this.children,
    this.config = const GlassGridConfig(),
    this.columns,
    this.spacing,
    this.runSpacing,
    this.minItemWidth,
    this.maxColumns,
    this.expandItems,
    this.alignment,
    this.runAlignment,
    this.crossAxisAlignment,
    this.textDirection,
    this.verticalDirection,
  });

  /// Éléments de la grille.
  final List<Widget> children;

  /// Configuration principale.
  final GlassGridConfig config;

  /// Override local du nombre de colonnes.
  ///
  /// Cette valeur ne modifie pas [GlassLayoutContext].
  final int? columns;

  /// Override de l'espacement horizontal.
  final double? spacing;

  /// Override de l'espacement vertical.
  final double? runSpacing;

  /// Override de la largeur minimale.
  final double? minItemWidth;

  /// Override du nombre maximum de colonnes.
  final int? maxColumns;

  /// Étire les enfants dans leur cellule.
  final bool? expandItems;

  final WrapAlignment? alignment;

  final WrapAlignment? runAlignment;

  final WrapCrossAlignment? crossAxisAlignment;

  final TextDirection? textDirection;

  final VerticalDirection? verticalDirection;

  GlassGridConfig get _effectiveConfig {
    return config.copyWith(
      spacing: spacing,
      runSpacing: runSpacing,
      minItemWidth: minItemWidth,
      maxColumns: maxColumns,
      expandItems: expandItems,
      alignment: alignment,
      runAlignment: runAlignment,
      crossAxisAlignment: crossAxisAlignment,
      textDirection: textDirection,
      verticalDirection: verticalDirection,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final glass = GlassLayoutScope.of(context);

    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final GlassGridConfig effectiveConfig =
            _effectiveConfig;

        final GlassGridDelegate delegate =
            const GlassGridDelegate();

        final GlassGridLayout layout =
            delegate.resolve(
          availableWidth: constraints.maxWidth,
          glass: glass,
          config: effectiveConfig,
          columnsOverride: columns,
        );

        return Wrap(
          spacing: effectiveConfig.spacing,
          runSpacing: effectiveConfig.runSpacing,
          alignment: effectiveConfig.alignment,
          runAlignment: effectiveConfig.runAlignment,
          crossAxisAlignment:
              effectiveConfig.crossAxisAlignment,
          textDirection:
              effectiveConfig.textDirection,
          verticalDirection:
              effectiveConfig.verticalDirection,
          children: [
            for (final Widget child in children)
              GlassGridItem(
                width: layout.itemWidth,
                expand: effectiveConfig.expandItems,
                child: child,
              ),
          ],
        );
      },
    );
  }
}