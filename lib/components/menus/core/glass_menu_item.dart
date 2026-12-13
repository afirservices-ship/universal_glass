
import 'package:flutter/material.dart';

import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// GLASS MENU ITEM
/// ============================================================================
///
/// Modèle représentant un élément du menu Glass.
///
/// Cette classe centralise :
/// - Le contenu textuel et les icônes.
/// - L'état activé, visible et sélectionné.
/// - Les couleurs et le dégradé.
/// - Le style Glass.
/// - La configuration de la bulle d'icône.
/// - La transformation visuelle facultative de la bulle.
///
/// Exemple :
///
/// ```dart
/// GlassMenuItem(
///   id: 'home',
///   label: 'Accueil',
///   icon: Icons.home_outlined,
///   iconBubble: true,
///   iconBubbleSize: 40,
///   transform: const GlassControlTransform.relief(depth: 3),
///   onPressed: () {},
/// )
/// ```
@immutable
class GlassMenuItem {
  const GlassMenuItem({
    required this.label,
    this.icon,
    this.trailing,
    this.subtitle,
    this.onPressed,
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

    // Configuration de l'icône.
    this.onlyIcon = false,
    this.iconBubble = false,
    this.iconBubbleCircle = true,
    this.iconBubbleSize = 40,
    this.iconBubbleRadius = 12,
    this.iconBubbleColor,
    this.iconBubbleBorderColor,
    this.iconBubbleIconColor,
    this.iconBubbleBorderWidth = 0,
    this.iconBubblePadding = EdgeInsets.zero,

    // Transformation visuelle de la bulle.
    this.transform,

    this.id,
  });

  // --------------------------------------------------------------------------
  // CONTENU
  // --------------------------------------------------------------------------

  /// Libellé principal de l'élément.
  final String label;

  /// Icône principale.
  final IconData? icon;

  /// Widget affiché à droite du contenu.
  final Widget? trailing;

  /// Texte secondaire facultatif.
  final String? subtitle;

  /// Action exécutée lors de la sélection.
  final VoidCallback? onPressed;

  /// Identifiant facultatif de l'élément.
  final String? id;

  // --------------------------------------------------------------------------
  // ÉTATS
  // --------------------------------------------------------------------------

  /// Indique si l'élément est activé.
  final bool enabled;

  /// Indique si l'élément doit être affiché.
  final bool visible;

  /// Indique si l'élément représente une action destructive.
  final bool isDestructive;

  /// Indique si l'élément est sélectionné.
  final bool isSelected;

  /// Badge facultatif, par exemple un compteur ou une notification.
  final String? badge;

  /// Retourne `true` si l'élément est activé et possède une action.
  bool get isEnabled => enabled && onPressed != null;

  // --------------------------------------------------------------------------
  // COULEURS ET STYLE
  // --------------------------------------------------------------------------

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Couleur du contenu et du texte.
  final Color? foregroundColor;

  /// Couleur de l'icône principale.
  final Color? iconColor;

  /// Dégradé de fond facultatif.
  final Gradient? gradient;

  /// Style Glass facultatif.
  ///
  /// Le type reste volontairement dynamique afin de préserver la compatibilité
  /// avec le type de style déjà utilisé par l'architecture du menu.
  final dynamic glassStyle;

  // --------------------------------------------------------------------------
  // CONFIGURATION DE L'ICÔNE
  // --------------------------------------------------------------------------

  /// Affiche uniquement l'icône, sans le libellé dans le rendu prévu à cet effet.
  final bool onlyIcon;

  /// Active l'affichage de l'icône dans une bulle.
  final bool iconBubble;

  /// Utilise une forme circulaire pour la bulle.
  ///
  /// Si `false`, la bulle utilise un rectangle aux coins arrondis.
  final bool iconBubbleCircle;

  /// Dimension de la bulle d'icône.
  final double iconBubbleSize;

  /// Rayon des coins lorsque la bulle n'est pas circulaire.
  final double iconBubbleRadius;

  /// Couleur de fond de la bulle.
  final Color? iconBubbleColor;

  /// Couleur de la bordure de la bulle.
  final Color? iconBubbleBorderColor;

  /// Couleur de l'icône dans la bulle.
  final Color? iconBubbleIconColor;

  /// Épaisseur de la bordure de la bulle.
  ///
  /// Une valeur inférieure ou égale à zéro désactive la bordure.
  final double iconBubbleBorderWidth;

  /// Espacement intérieur de la bulle.
  final EdgeInsetsGeometry iconBubblePadding;

  // --------------------------------------------------------------------------
  // TRANSFORMATION VISUELLE
  // --------------------------------------------------------------------------

  /// Transformation visuelle facultative appliquée à la décoration de la bulle.
  ///
  /// Permet notamment d'utiliser les effets disponibles dans
  /// [GlassControlTransform] :
  ///
  /// - Relief.
  /// - Trois dimensions.
  /// - Biseau.
  /// - Effet concave ou convexe.
  /// - Néon.
  /// - Neumorphisme.
  ///
  /// Cette propriété concerne la décoration de la bulle d'icône dans
  /// `GlassMenuItemWidget`. Elle ne transforme pas automatiquement la surface
  /// complète du menu.
  ///
  /// Si cette propriété vaut `null`, la décoration habituelle est conservée.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// GlassMenuItem(
  ///   label: 'Accueil',
  ///   icon: Icons.home_outlined,
  ///   iconBubble: true,
  ///   transform: const GlassControlTransform.relief(depth: 3),
  /// )
  /// ```
  final GlassControlTransform? transform;

  // --------------------------------------------------------------------------
  // COPY WITH
  // --------------------------------------------------------------------------

  /// Crée une copie en remplaçant les propriétés indiquées.
  ///
  /// Pour les propriétés nullables, transmettre `null` conserve la valeur
  /// existante. Utiliser [copyWithNullable] pour effacer explicitement une
  /// propriété nullable.
  GlassMenuItem copyWith({
    String? label,
    IconData? icon,
    Widget? trailing,
    String? subtitle,
    VoidCallback? onPressed,
    bool? enabled,
    bool? visible,
    bool? isDestructive,
    bool? isSelected,
    String? badge,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Gradient? gradient,
    dynamic glassStyle,
    bool? onlyIcon,
    bool? iconBubble,
    bool? iconBubbleCircle,
    double? iconBubbleSize,
    double? iconBubbleRadius,
    Color? iconBubbleColor,
    Color? iconBubbleBorderColor,
    Color? iconBubbleIconColor,
    double? iconBubbleBorderWidth,
    EdgeInsetsGeometry? iconBubblePadding,
    GlassControlTransform? transform,
    String? id,
  }) {
    return GlassMenuItem(
      label: label ?? this.label,
      icon: icon ?? this.icon,
      trailing: trailing ?? this.trailing,
      subtitle: subtitle ?? this.subtitle,
      onPressed: onPressed ?? this.onPressed,
      enabled: enabled ?? this.enabled,
      visible: visible ?? this.visible,
      isDestructive: isDestructive ?? this.isDestructive,
      isSelected: isSelected ?? this.isSelected,
      badge: badge ?? this.badge,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      iconColor: iconColor ?? this.iconColor,
      gradient: gradient ?? this.gradient,
      glassStyle: glassStyle ?? this.glassStyle,
      onlyIcon: onlyIcon ?? this.onlyIcon,
      iconBubble: iconBubble ?? this.iconBubble,
      iconBubbleCircle: iconBubbleCircle ?? this.iconBubbleCircle,
      iconBubbleSize: iconBubbleSize ?? this.iconBubbleSize,
      iconBubbleRadius: iconBubbleRadius ?? this.iconBubbleRadius,
      iconBubbleColor: iconBubbleColor ?? this.iconBubbleColor,
      iconBubbleBorderColor:
          iconBubbleBorderColor ?? this.iconBubbleBorderColor,
      iconBubbleIconColor: iconBubbleIconColor ?? this.iconBubbleIconColor,
      iconBubbleBorderWidth:
          iconBubbleBorderWidth ?? this.iconBubbleBorderWidth,
      iconBubblePadding: iconBubblePadding ?? this.iconBubblePadding,
      transform: transform ?? this.transform,
      id: id ?? this.id,
    );
  }

  // --------------------------------------------------------------------------
  // COPY WITH NULLABLE
  // --------------------------------------------------------------------------

  /// Crée une copie en permettant d'effacer explicitement les propriétés
  /// nullables grâce à [clearFields].
  ///
  /// Les noms pris en charge dans `clearFields` sont :
  ///
  /// - `icon`
  /// - `trailing`
  /// - `subtitle`
  /// - `onPressed`
  /// - `badge`
  /// - `backgroundColor`
  /// - `foregroundColor`
  /// - `iconColor`
  /// - `gradient`
  /// - `glassStyle`
  /// - `iconBubbleColor`
  /// - `iconBubbleBorderColor`
  /// - `iconBubbleIconColor`
  /// - `transform`
  /// - `id`
  ///
  /// Exemple :
  ///
  /// ```dart
  /// final updatedItem = item.copyWithNullable(
  ///   transform: null,
  ///   clearFields: {'transform'},
  /// );
  /// ```
  GlassMenuItem copyWithNullable({
    String? label,
    IconData? icon,
    Widget? trailing,
    String? subtitle,
    VoidCallback? onPressed,
    bool? enabled,
    bool? visible,
    bool? isDestructive,
    bool? isSelected,
    String? badge,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Gradient? gradient,
    dynamic glassStyle,
    bool? onlyIcon,
    bool? iconBubble,
    bool? iconBubbleCircle,
    double? iconBubbleSize,
    double? iconBubbleRadius,
    Color? iconBubbleColor,
    Color? iconBubbleBorderColor,
    Color? iconBubbleIconColor,
    double? iconBubbleBorderWidth,
    EdgeInsetsGeometry? iconBubblePadding,
    GlassControlTransform? transform,
    String? id,
    Set<String> clearFields = const <String>{},
  }) {
    return GlassMenuItem(
      label: label ?? this.label,
      icon: clearFields.contains('icon') ? null : icon ?? this.icon,
      trailing: clearFields.contains('trailing')
          ? null
          : trailing ?? this.trailing,
      subtitle: clearFields.contains('subtitle')
          ? null
          : subtitle ?? this.subtitle,
      onPressed: clearFields.contains('onPressed')
          ? null
          : onPressed ?? this.onPressed,
      enabled: enabled ?? this.enabled,
      visible: visible ?? this.visible,
      isDestructive: isDestructive ?? this.isDestructive,
      isSelected: isSelected ?? this.isSelected,
      badge: clearFields.contains('badge') ? null : badge ?? this.badge,
      backgroundColor: clearFields.contains('backgroundColor')
          ? null
          : backgroundColor ?? this.backgroundColor,
      foregroundColor: clearFields.contains('foregroundColor')
          ? null
          : foregroundColor ?? this.foregroundColor,
      iconColor: clearFields.contains('iconColor')
          ? null
          : iconColor ?? this.iconColor,
      gradient:
          clearFields.contains('gradient') ? null : gradient ?? this.gradient,
      glassStyle: clearFields.contains('glassStyle')
          ? null
          : glassStyle ?? this.glassStyle,
      onlyIcon: onlyIcon ?? this.onlyIcon,
      iconBubble: iconBubble ?? this.iconBubble,
      iconBubbleCircle: iconBubbleCircle ?? this.iconBubbleCircle,
      iconBubbleSize: iconBubbleSize ?? this.iconBubbleSize,
      iconBubbleRadius: iconBubbleRadius ?? this.iconBubbleRadius,
      iconBubbleColor: clearFields.contains('iconBubbleColor')
          ? null
          : iconBubbleColor ?? this.iconBubbleColor,
      iconBubbleBorderColor: clearFields.contains('iconBubbleBorderColor')
          ? null
          : iconBubbleBorderColor ?? this.iconBubbleBorderColor,
      iconBubbleIconColor: clearFields.contains('iconBubbleIconColor')
          ? null
          : iconBubbleIconColor ?? this.iconBubbleIconColor,
      iconBubbleBorderWidth:
          iconBubbleBorderWidth ?? this.iconBubbleBorderWidth,
      iconBubblePadding: iconBubblePadding ?? this.iconBubblePadding,
      transform: clearFields.contains('transform')
          ? null
          : transform ?? this.transform,
      id: clearFields.contains('id') ? null : id ?? this.id,
    );
  }
}

