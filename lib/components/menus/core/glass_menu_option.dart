import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_menu_item.dart';

/// ============================================================================
/// GLASS MENU OPTION
/// ============================================================================
///
/// Modèle générique représentant une option sélectionnable dans un menu Glass.
///
/// Contrairement à [GlassMenuItem], qui représente principalement une action,
/// [GlassMenuOption] associe chaque entrée à une valeur typée.
///
/// Le menu peut ainsi retourner directement la valeur sélectionnée sans que
/// l'appelant ait besoin de rechercher l'option correspondante.
///
/// Exemple :
///
/// ```dart
/// const GlassMenuOption<String>(
///   label: 'Plus récents',
///   value: 'recent',
///   icon: Icons.schedule,
/// )
/// ```
@immutable
class GlassMenuOption<T> {
  const GlassMenuOption({
    required this.label,
    required this.value,
    this.icon,
    this.trailing,
    this.subtitle,
    this.enabled = true,
    this.visible = true,
    this.isDestructive = false,
    this.isSelected = false,
    this.badge,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.gradient,
    this.glassStyle,
    this.onlyIcon = false,
    this.iconBubble = false,
    this.iconBubbleCircle = true,
    this.iconBubbleSize = 36,
    this.iconBubbleRadius = 10,
    this.iconBubbleColor,
    this.iconBubbleIconColor,
    this.iconBubbleBorderColor,
    this.iconBubbleBorderWidth = 0,
    this.iconBubblePadding = const EdgeInsets.all(4),
    this.transform,
    this.id,
  });

  /// Libellé visible de l'option.
  final String label;

  /// Valeur retournée lorsque l'option est sélectionnée.
  final T value;

  /// Icône principale.
  final IconData? icon;

  /// Widget complémentaire affiché à droite.
  final Widget? trailing;

  /// Texte secondaire.
  final String? subtitle;

  /// Indique si l'option peut être sélectionnée.
  final bool enabled;

  /// Indique si l'option doit être affichée.
  final bool visible;

  /// Indique si l'option représente une action destructive.
  final bool isDestructive;

  /// Indique si l'option est actuellement sélectionnée.
  final bool isSelected;

  /// Texte du badge.
  final String? badge;

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Couleur du texte.
  final Color? foregroundColor;

  /// Couleur de l'icône classique.
  final Color? iconColor;

  /// Dégradé personnalisé.
  final Gradient? gradient;

  /// Style Glass individuel.
  final GlassStyle? glassStyle;

  /// Affiche l'icône sans bulle.
  ///
  /// Cette option est prioritaire sur [iconBubble].
  final bool onlyIcon;

  /// Active l'affichage de la bulle autour de l'icône.
  final bool iconBubble;

  /// Indique si la bulle est circulaire.
  final bool iconBubbleCircle;

  /// Taille de la bulle.
  final double iconBubbleSize;

  /// Rayon des coins de la bulle rectangulaire.
  final double iconBubbleRadius;

  /// Couleur de fond de la bulle.
  final Color? iconBubbleColor;

  /// Couleur de l'icône dans la bulle.
  final Color? iconBubbleIconColor;

  /// Couleur de la bordure de la bulle.
  final Color? iconBubbleBorderColor;

  /// Épaisseur de la bordure de la bulle.
  final double iconBubbleBorderWidth;

  /// Espacement intérieur de la bulle.
  final EdgeInsetsGeometry iconBubblePadding;

  /// Transformation visuelle appliquée à la bulle.
  final GlassControlTransform? transform;

  /// Identifiant facultatif de l'option.
  final String? id;

  /// Convertit l'option en élément compatible avec le moteur popup existant.
  ///
  /// La valeur typée reste portée par [GlassMenuOption]. Elle n'est pas
  /// ajoutée à [GlassMenuItem], afin de préserver son modèle historique.
  GlassMenuItem toMenuItem({
    required VoidCallback onPressed,
  }) {
    return GlassMenuItem(
      label: label,
      icon: icon,
      trailing: trailing,
      subtitle: subtitle,
      onPressed: onPressed,
      enabled: enabled,
      visible: visible,
      isDestructive: isDestructive,
      isSelected: isSelected,
      badge: badge,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      iconColor: iconColor,
      gradient: gradient,
      glassStyle: glassStyle,
      onlyIcon: onlyIcon,
      iconBubble: iconBubble,
      iconBubbleCircle: iconBubbleCircle,
      iconBubbleSize: iconBubbleSize,
      iconBubbleRadius: iconBubbleRadius,
      iconBubbleColor: iconBubbleColor,
      iconBubbleIconColor: iconBubbleIconColor,
      iconBubbleBorderColor: iconBubbleBorderColor,
      iconBubbleBorderWidth: iconBubbleBorderWidth,
      iconBubblePadding: iconBubblePadding,
      transform: transform,
      id: id,
    );
  }
}

