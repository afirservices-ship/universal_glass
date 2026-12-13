
import 'package:flutter/material.dart';

import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// GLASS APP BAR MENU ACTION
/// ============================================================================
///
/// Modèle représentant une action affichée dans le menu responsive de l'AppBar.
///
/// Chaque action peut personnaliser :
/// - son libellé et son icône ;
/// - son état activé ou désactivé ;
/// - sa couleur de fond, son texte et son icône ;
/// - son gradient et son style Glass ;
/// - l'apparence de la bulle entourant l'icône ;
/// - la transformation visuelle appliquée à cette bulle.
///
/// Si aucune apparence n'est définie, le composant d'affichage utilise
/// l'apparence par défaut du thème Glass actif.
///
/// Exemple :
///
/// ```dart
/// GlassAppBarMenuAction(
///   label: 'Navigation',
///   icon: Icons.menu_rounded,
///   onPressed: () {},
///   iconBubble: true,
///   iconBubbleCircle: true,
///   iconBubbleSize: 40,
///   transform: const GlassControlTransform.relief(depth: 3),
/// )
/// ```
@immutable
class GlassAppBarMenuAction {
  const GlassAppBarMenuAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.enabled = true,

    // Apparence générale.
    this.backgroundColor,
    this.color,
    this.iconColor,
    this.gradient,
    this.glassStyle,

    // Configuration de la bulle d'icône.
    this.iconBubble = false,
    this.iconBubbleCircle = true,
    this.iconBubbleSize = 40.0,
    this.iconBubbleRadius = 12.0,
    this.iconBubbleColor,
    this.iconBubbleBorderColor,
    this.iconBubbleIconColor,
    this.iconBubbleBorderWidth = 0.0,
    this.iconBubblePadding = EdgeInsets.zero,

    // Transformation visuelle de la bulle.
    this.transform,
  });

  // ===========================================================================
  // ACTION
  // ===========================================================================

  /// Libellé affiché dans le menu.
  final String label;

  /// Icône principale de l'action.
  final IconData icon;

  /// Callback exécuté lors de la sélection.
  final VoidCallback onPressed;

  /// Indique si l'action peut être sélectionnée.
  final bool enabled;

  // ===========================================================================
  // APPARENCE GÉNÉRALE
  // ===========================================================================

  /// Couleur de fond personnalisée de l'action.
  ///
  /// Utilisée lorsqu'aucun gradient prioritaire n'est appliqué.
  final Color? backgroundColor;

  /// Couleur principale du contenu de l'action.
  ///
  /// Peut servir à la couleur du texte et, en l'absence de [iconColor],
  /// à la couleur de l'icône.
  final Color? color;

  /// Couleur spécifique de l'icône.
  ///
  /// Prioritaire sur [color] pour l'icône principale.
  final Color? iconColor;

  /// Gradient personnalisé du fond de l'action.
  ///
  /// Lorsqu'il est défini, le composant d'affichage doit le privilégier
  /// par rapport à [backgroundColor].
  final Gradient? gradient;

  /// Style visuel Glass associé à l'action.
  ///
  /// Le composant d'affichage doit appliquer ce style avec le système
  /// de rendu Glass approprié.
  final GlassStyle? glassStyle;

  // ===========================================================================
  // CONFIGURATION DE LA BULLE D'ICÔNE
  // ===========================================================================

  /// Active l'affichage de l'icône dans une bulle.
  final bool iconBubble;

  /// Indique si la bulle utilise une forme circulaire.
  ///
  /// Si `false`, elle utilise un rectangle aux coins arrondis.
  final bool iconBubbleCircle;

  /// Dimension de la bulle d'icône.
  final double iconBubbleSize;

  /// Rayon des coins lorsque la bulle n'est pas circulaire.
  final double iconBubbleRadius;

  /// Couleur de fond personnalisée de la bulle.
  ///
  /// Si `null`, le composant d'affichage choisit la couleur selon
  /// le thème Glass actif.
  final Color? iconBubbleColor;

  /// Couleur de la bordure de la bulle.
  final Color? iconBubbleBorderColor;

  /// Couleur spécifique de l'icône à l'intérieur de la bulle.
  ///
  /// Si elle est définie, elle est prioritaire sur [iconColor] et [color]
  /// pour l'icône affichée dans la bulle.
  final Color? iconBubbleIconColor;

  /// Épaisseur de la bordure de la bulle.
  ///
  /// Une valeur inférieure ou égale à zéro désactive la bordure.
  final double iconBubbleBorderWidth;

  /// Espacement intérieur de la bulle.
  final EdgeInsetsGeometry iconBubblePadding;

  // ===========================================================================
  // TRANSFORMATION VISUELLE
  // ===========================================================================

  /// Transformation visuelle facultative appliquée à la décoration de la bulle.
  ///
  /// Permet notamment d'utiliser les effets disponibles dans
  /// [GlassControlTransform] :
  ///
  /// - relief ;
  /// - effet tridimensionnel ;
  /// - biseau ;
  /// - effet concave ou convexe ;
  /// - néon ;
  /// - neumorphisme.
  ///
  /// La transformation concerne la bulle de l'icône. Elle ne transforme pas
  /// automatiquement la surface complète de l'action ou du menu.
  ///
  /// Si cette propriété vaut `null`, la décoration habituelle est conservée.
  final GlassControlTransform? transform;
}

