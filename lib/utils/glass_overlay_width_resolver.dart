import 'package:flutter/material.dart';

/// ============================================================================
/// GLASS OVERLAY WIDTH RESOLVER
/// ============================================================================
///
/// Résout la largeur d'un overlay Glass à partir de la largeur réelle
/// du widget leader associé au [LayerLink].
///
/// Priorité :
///
/// 1. largeur réelle du leader ([LayerLink.leaderSize])
/// 2. largeur explicitement fournie
/// 3. fallback minimal
///
/// Cette logique garantit que les overlays Glass tels que Dropdown,
/// Search et Autocomplete utilisent la largeur réelle du champ source.
///
/// Le [LayerLink] reste la source géométrique prioritaire afin que
/// l'overlay reste parfaitement synchronisé avec son widget leader.
class GlassOverlayWidthResolver {
  const GlassOverlayWidthResolver._();

  /// Résout la largeur effective de l'overlay.
  ///
  /// La largeur réelle du leader est toujours prioritaire lorsqu'elle
  /// est disponible et valide.
  static double resolve({required LayerLink layerLink, double? width}) {
    final double? leaderWidth = layerLink.leaderSize?.width;

    if (leaderWidth != null && leaderWidth.isFinite && leaderWidth > 0.0) {
      return leaderWidth;
    }

    if (width != null && width.isFinite && width > 0.0) {
      return width;
    }

    return 1.0;
  }
}
