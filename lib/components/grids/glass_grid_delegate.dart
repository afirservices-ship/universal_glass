import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';

import 'glass_grid_columns.dart';
import 'glass_grid_config.dart';

/// Résultat du calcul d'une grille.
@immutable
class GlassGridLayout {
  const GlassGridLayout({
    required this.columns,
    required this.itemWidth,
    required this.availableWidth,
  });

  final int columns;

  final double itemWidth;

  final double availableWidth;
}

/// Moteur de calcul de [GlassGrid].
///
/// Cette classe ne construit aucun widget.
/// Elle ne dépend d'aucun état et peut donc évoluer indépendamment du rendu.
class GlassGridDelegate {
  const GlassGridDelegate();

  /// Calcule la largeur et le nombre de colonnes.
  GlassGridLayout resolve({
    required double availableWidth,
    required GlassLayoutContext glass,
    required GlassGridConfig config,
    int? columnsOverride,
  }) {
    final double width = _resolveWidth(
      availableWidth,
      glass,
    );

    final int columns = _resolveColumns(
      width: width,
      glass: glass,
      config: config,
      columnsOverride: columnsOverride,
    );

    final double itemWidth = _resolveItemWidth(
      width: width,
      columns: columns,
      spacing: config.spacing,
    );

    return GlassGridLayout(
      columns: columns,
      itemWidth: itemWidth,
      availableWidth: width,
    );
  }

  double _resolveWidth(
    double availableWidth,
    GlassLayoutContext glass,
  ) {
    if (availableWidth.isFinite && availableWidth > 0) {
      return availableWidth;
    }

    final double fallback = glass.effectiveMaxWidth;

    if (fallback.isFinite && fallback > 0) {
      return fallback;
    }

    return 500.0;
  }

  int _resolveColumns({
    required double width,
    required GlassLayoutContext glass,
    required GlassGridConfig config,
    required int? columnsOverride,
  }) {
    if (columnsOverride != null) {
      return _clampColumns(
        columnsOverride,
        config,
      );
    }

    final GlassGridColumns policy = config.columns;

    final int resolved;

    if (policy is GlassGridFixedColumns) {
      resolved = policy.columns;
    } else if (policy is GlassGridResponsiveColumns) {
      resolved = _resolveResponsiveColumns(
        glass: glass,
        policy: policy,
      );
    } else if (policy is GlassGridAutoColumns) {
      resolved = _resolveAutoColumns(
        width: width,
        spacing: config.spacing,
        policy: policy,
        config: config,
      );
    } else {
      resolved = _resolveAutoColumns(
        width: width,
        spacing: config.spacing,
        policy: GlassGridAutoColumns(
          minItemWidth: config.minItemWidth,
          maxColumns: config.maxColumns,
        ),
        config: config,
      );
    }

    return _clampColumns(
      resolved,
      config,
    );
  }

  int _resolveResponsiveColumns({
    required GlassLayoutContext glass,
    required GlassGridResponsiveColumns policy,
  }) {
    if (glass.isLargeDesktop || glass.isDesktop) {
      return policy.desktop;
    }

    if (glass.isTablet) {
      return policy.tablet;
    }

    return policy.mobile;
  }

  int _resolveAutoColumns({
    required double width,
    required double spacing,
    required GlassGridAutoColumns policy,
    required GlassGridConfig config,
  }) {
    final double minWidth = math.max(
      1.0,
      policy.minItemWidth > 0
          ? policy.minItemWidth
          : config.minItemWidth,
    );

    final int possibleColumns =
        ((width + spacing) / (minWidth + spacing)).floor();

    return _clamp(
      possibleColumns,
      policy.minColumns,
      math.min(
        policy.maxColumns,
        config.maxColumns,
      ),
    );
  }

  double _resolveItemWidth({
    required double width,
    required int columns,
    required double spacing,
  }) {
    if (columns <= 1) {
      return math.max(
        10.0,
        width,
      );
    }

    final double totalSpacing =
        spacing * (columns - 1);

    final double available =
        width - totalSpacing;

    return math.max(
      10.0,
      available / columns,
    );
  }

  int _clampColumns(
    int value,
    GlassGridConfig config,
  ) {
    return _clamp(
      value,
      1,
      math.max(1, config.maxColumns),
    );
  }

  int _clamp(
    int value,
    int min,
    int max,
  ) {
    return value.clamp(
      math.min(min, max),
      math.max(min, max),
    );
  }
}