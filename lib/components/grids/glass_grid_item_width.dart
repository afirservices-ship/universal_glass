
// ignore: dangling_library_doc_comments
/// ============================================================================
/// GLASS GRID ITEM WIDTH
/// ============================================================================
///
/// Définit la stratégie de largeur utilisée par [GlassResponsiveGrid].
///
/// Modes disponibles :
///
/// - [GlassGridItemWidth.content] : largeur naturelle de l'enfant.
/// - [GlassGridItemWidth.equal]   : largeur égale calculée par la grille.
/// - [GlassGridItemWidth.fill]    : largeur complète de la cellule.
/// - [GlassGridItemWidth.fixed]   : largeur explicitement définie.
///
/// Exemples :
///
/// ```dart
/// GlassGridItemWidth.content
/// GlassGridItemWidth.equal
/// GlassGridItemWidth.fill
/// GlassGridItemWidth.fixed(150)
/// GlassGridItemWidth.fixed(200)
/// ```
///
/// ============================================================================

sealed class GlassGridItemWidth {
  const GlassGridItemWidth();

  static const GlassGridItemWidth content = _Content();
  static const GlassGridItemWidth equal = _Equal();
  static const GlassGridItemWidth fill = _Fill();

  const factory GlassGridItemWidth.fixed(double width) = _Fixed;

  /// Indique si la largeur utilise le mode [content].
  bool get isContent => this is _Content;

  /// Indique si la largeur utilise le mode [equal].
  bool get isEqual => this is _Equal;

  /// Indique si la largeur utilise le mode [fill].
  bool get isFill => this is _Fill;

  /// Indique si la largeur utilise le mode [fixed].
  bool get isFixed => this is _Fixed;

  /// Retourne la largeur fixe lorsqu'elle est configurée.
  ///
  /// Retourne `null` pour [content], [equal] et [fill].
  double? get fixedWidth {
    final GlassGridItemWidth value = this;

    if (value case final _Fixed fixed) {
      return fixed.width;
    }

    return null;
  }
}

final class _Content extends GlassGridItemWidth {
  const _Content();
}

final class _Equal extends GlassGridItemWidth {
  const _Equal();
}

final class _Fill extends GlassGridItemWidth {
  const _Fill();
}

final class _Fixed extends GlassGridItemWidth {
  final double width;

  const _Fixed(this.width);
}

