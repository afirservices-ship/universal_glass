import 'package:flutter/material.dart';

/// ============================================================================
/// GLASS COUNT ROW CONFIG
/// ============================================================================
///
/// Configuration visuelle et comportementale de GlassCountRow.
///
/// Centralise :
/// - les paramètres responsive ;
/// - les dimensions et espacements ;
/// - l'apparence de l'indicateur ;
/// - les paramètres du bouton de réinitialisation.
///
/// Ne contient aucune logique métier.
///
class GlassCountRowConfig {
  const GlassCountRowConfig({
    this.compact = false,
    this.iconSize,
    this.fontSize,
    this.spacing,
    this.showReset = false,
    this.resetLabel = 'Réinitialiser',
    this.resetIcon = Icons.filter_alt_off_rounded,
    this.resetHeight = 46.0,
    this.foregroundColor,
    this.resetTextStyle,
    this.showIcon = true,
  });

  // ==========================================================================
  // RESPONSIVE
  // ==========================================================================

  /// Active la présentation compacte.
  final bool compact;

  // ==========================================================================
  // ICÔNE
  // ==========================================================================

  /// Taille de l'icône principale.
  final double? iconSize;

  /// Indique si l'icône principale doit être affichée.
  final bool showIcon;

  // ==========================================================================
  // TEXTE ET ESPACEMENT
  // ==========================================================================

  /// Taille du texte.
  final double? fontSize;

  /// Espacement entre les éléments.
  final double? spacing;

  // ==========================================================================
  // ACTION DE RÉINITIALISATION
  // ==========================================================================

  /// Affiche ou non le bouton de réinitialisation.
  final bool showReset;

  /// Libellé du bouton.
  final String resetLabel;

  /// Icône du bouton.
  final IconData resetIcon;

  /// Hauteur du bouton.
  final double resetHeight;

  /// Style du texte du bouton.
  final TextStyle? resetTextStyle;

  // ==========================================================================
  // COULEURS
  // ==========================================================================

  /// Couleur principale de l'indicateur.
  ///
  /// Si null, la couleur est récupérée depuis GlassLayoutScope.
  final Color? foregroundColor;
}