
import 'package:flutter/material.dart';

import 'glass_grid_columns.dart';

/// Configuration d'un [GlassGrid].
@immutable
class GlassGridConfig {
  const GlassGridConfig({
    this.columns = const GlassGridColumns.auto(),
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.minItemWidth = 260.0,
    this.maxColumns = 6,
    this.expandItems = true,
    this.alignment = WrapAlignment.start,
    this.runAlignment = WrapAlignment.start,
    this.crossAxisAlignment = WrapCrossAlignment.start,
    this.textDirection,
    this.verticalDirection = VerticalDirection.down,
  });

  /// Politique de calcul des colonnes.
  final GlassGridColumns columns;

  /// Espacement horizontal.
  final double spacing;

  /// Espacement vertical.
  final double runSpacing;

  /// Largeur minimale souhaitée d'un élément en mode automatique.
  ///
  /// Utilisée également comme valeur par défaut lorsque [columns] est
  /// construit avec [GlassGridColumns.auto].
  final double minItemWidth;

  /// Nombre maximum de colonnes.
  final int maxColumns;

  /// Étire les éléments sur la largeur de leur cellule.
  final bool expandItems;

  final WrapAlignment alignment;

  final WrapAlignment runAlignment;

  final WrapCrossAlignment crossAxisAlignment;

  final TextDirection? textDirection;

  final VerticalDirection verticalDirection;

  /// Configuration automatique standard.
  static const auto = GlassGridConfig();

  /// Configuration compacte.
  static const compact = GlassGridConfig(
    spacing: 10.0,
    runSpacing: 10.0,
    minItemWidth: 220.0,
  );

  /// Configuration confortable.
  static const comfortable = GlassGridConfig(
    spacing: 16.0,
    runSpacing: 16.0,
    minItemWidth: 260.0,
  );

  /// Retourne une copie modifiée.
  GlassGridConfig copyWith({
    GlassGridColumns? columns,
    double? spacing,
    double? runSpacing,
    double? minItemWidth,
    int? maxColumns,
    bool? expandItems,
    WrapAlignment? alignment,
    WrapAlignment? runAlignment,
    WrapCrossAlignment? crossAxisAlignment,
    TextDirection? textDirection,
    VerticalDirection? verticalDirection,
  }) {
    return GlassGridConfig(
      columns: columns ?? this.columns,
      spacing: spacing ?? this.spacing,
      runSpacing: runSpacing ?? this.runSpacing,
      minItemWidth: minItemWidth ?? this.minItemWidth,
      maxColumns: maxColumns ?? this.maxColumns,
      expandItems: expandItems ?? this.expandItems,
      alignment: alignment ?? this.alignment,
      runAlignment: runAlignment ?? this.runAlignment,
      crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
      textDirection: textDirection ?? this.textDirection,
      verticalDirection: verticalDirection ?? this.verticalDirection,
    );
  }
}