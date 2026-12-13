import 'package:flutter/foundation.dart';

/// Mode de calcul des colonnes d'un [GlassGrid].
///
/// L'objectif est de séparer la politique de colonnes du moteur de layout.
@immutable
sealed class GlassGridColumns {
  const GlassGridColumns();

  /// Calcul automatique basé sur la largeur disponible.
  const factory GlassGridColumns.auto({
    double minItemWidth,
    int minColumns,
    int maxColumns,
  }) = GlassGridAutoColumns;

  /// Nombre fixe de colonnes.
  const factory GlassGridColumns.fixed(
    int columns,
  ) = GlassGridFixedColumns;

  /// Nombre de colonnes dépendant du breakpoint Glass.
  const factory GlassGridColumns.responsive({
    int mobile,
    int tablet,
    int desktop,
  }) = GlassGridResponsiveColumns;
}

/// Colonnes calculées automatiquement.
@immutable
class GlassGridAutoColumns extends GlassGridColumns {
  const GlassGridAutoColumns({
    this.minItemWidth = 260.0,
    this.minColumns = 1,
    this.maxColumns = 6,
  });

  final double minItemWidth;

  final int minColumns;

  final int maxColumns;
}

/// Nombre fixe de colonnes.
@immutable
class GlassGridFixedColumns extends GlassGridColumns {
  const GlassGridFixedColumns(this.columns);

  final int columns;
}

/// Colonnes déterminées selon le contexte Glass.
@immutable
class GlassGridResponsiveColumns extends GlassGridColumns {
  const GlassGridResponsiveColumns({
    this.mobile = 1,
    this.tablet = 2,
    this.desktop = 4,
  });

  final int mobile;

  final int tablet;

  final int desktop;
}