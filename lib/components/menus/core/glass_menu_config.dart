import 'package:flutter/material.dart';

import 'package:universal_glass/enums/glass_enums.dart';

import 'glass_menu_types.dart';

/// ============================================================================
/// GLASS MENU CONFIG
/// ============================================================================
///
/// Configuration partagée des menus Glass.
///
/// Cette classe regroupe :
/// - le type de menu ;
/// - l'apparence du conteneur ;
/// - les dimensions et les espacements ;
/// - le positionnement ;
/// - le comportement à l'ouverture et à la sélection ;
/// - les effets visuels.
///
/// Les valeurs explicitement fournies sont prioritaires.
/// Les valeurs absentes sont résolues par GlassMenuResolver.
///
/// Cette configuration peut être utilisée par les menus popup et latéraux.
@immutable
class GlassMenuConfig {
const GlassMenuConfig({
this.type = GlassMenuType.auto,


// Apparence générale.
this.backgroundColor,
this.backgroundOpacity = 1.0,
this.gradient,
this.foregroundColor,
this.borderColor,
this.borderWidth = 0.0,
this.borderRadius = 14.0,
this.elevation = 8.0,
this.glassStyle,

// Espacements.
this.padding = const EdgeInsets.all(6.0),
this.itemPadding = const EdgeInsets.symmetric(
  horizontal: 12.0,
  vertical: 10.0,
),
this.itemSpacing = 2.0,

// Dimensions.
this.minWidth = 180.0,
this.maxWidth = 320.0,
this.width,
this.maxHeight,

// Positionnement.
this.side = GlassMenuSide.right,
this.alignment = GlassMenuAlignment.start,
this.offset = Offset.zero,

/// Ouvre le menu sous le déclencheur plutôt qu'à sa hauteur.
///
/// Désactivé par défaut pour préserver le comportement des menus existants.
this.openBelowTrigger = false,

/// Fait descendre le menu depuis le haut lors de son ouverture.
///
/// Désactivé par défaut pour préserver l'animation des menus existants.
this.slideDownAnimation = false,

// Comportement.
this.closeOnItemTap = true,
this.closeOnOutsideTap = true,
this.enableAnimation = true,
this.animationDuration = const Duration(milliseconds: 180),

// Effets.
this.disableBackdropEffects = true,
this.disableShadow = false,

// Présentation des actions.
this.showDividers = false,


})  : assert(
backgroundOpacity >= 0.0 && backgroundOpacity <= 1.0,
'backgroundOpacity doit être compris entre 0.0 et 1.0.',
),
assert(borderWidth >= 0.0),
assert(borderRadius >= 0.0),
assert(elevation >= 0.0),
assert(minWidth >= 0.0),
assert(maxWidth >= minWidth),
assert(width == null || width >= 0.0),
assert(maxHeight == null || maxHeight >= 0.0),
assert(itemSpacing >= 0.0);

// ==========================================================================
// TYPE
// ==========================================================================

/// Mode d'affichage du menu.
///
/// [GlassMenuType.auto] permet au composant de choisir son mode selon
/// le contexte et les règles définies par l'implémentation.
final GlassMenuType type;

// ==========================================================================
// APPARENCE
// ==========================================================================

/// Couleur de fond du menu.
///
/// Lorsque cette valeur est absente, la couleur est résolue depuis le thème.
final Color? backgroundColor;

/// Opacité du fond, comprise entre 0.0 et 1.0.
final double backgroundOpacity;

/// Dégradé personnalisé du fond.
///
/// Lorsqu'il est défini, il est prioritaire sur la couleur unie.
final Gradient? gradient;

/// Couleur du contenu du menu.
final Color? foregroundColor;

/// Couleur de la bordure.
final Color? borderColor;

/// Épaisseur de la bordure.
final double borderWidth;

/// Rayon des coins.
final double borderRadius;

/// Élévation visuelle du menu.
final double elevation;

/// Style Glass facultatif du conteneur.
///
/// Permet notamment de conserver les styles de surface utilisés par
/// le menu mobile actuel de l'AppBar.
final GlassStyle? glassStyle;

// ==========================================================================
// ESPACEMENTS
// ==========================================================================

/// Espacement intérieur du conteneur global.
final EdgeInsetsGeometry padding;

/// Espacement intérieur de chaque action.
final EdgeInsetsGeometry itemPadding;

/// Espacement entre les actions.
final double itemSpacing;

// ==========================================================================
// DIMENSIONS
// ==========================================================================

/// Largeur minimale.
final double minWidth;

/// Largeur maximale.
final double maxWidth;

/// Largeur explicite facultative.
final double? width;

/// Hauteur maximale facultative.
final double? maxHeight;

// ==========================================================================
// POSITIONNEMENT
// ==========================================================================

/// Côté d'ouverture du menu latéral.
final GlassMenuSide side;

/// Alignement du popup par rapport à son déclencheur.
final GlassMenuAlignment alignment;

/// Décalage du menu par rapport à sa position calculée.
final Offset offset;

/// Ouvre le menu sous le bord inférieur du déclencheur.
///
/// Lorsque cette option est activée, le menu est positionné à partir
/// du bord inférieur du bouton qui l'ouvre.
final bool openBelowTrigger;

/// Anime le menu en le faisant descendre à son ouverture.
///
/// Lorsque cette option est activée, le menu apparaît légèrement
/// au-dessus de sa position finale, puis descend progressivement.
final bool slideDownAnimation;

// ==========================================================================
// COMPORTEMENT
// ==========================================================================

/// Ferme le menu après la sélection d'une action.
final bool closeOnItemTap;

/// Ferme le menu lors d'un clic à l'extérieur.
final bool closeOnOutsideTap;

/// Active les animations.
final bool enableAnimation;

/// Durée des animations.
///
/// La durée est normalisée par le composant qui lance l'animation.
final Duration animationDuration;

// ==========================================================================
// EFFETS
// ==========================================================================

/// Désactive les effets d'arrière-plan Glass.
final bool disableBackdropEffects;

/// Désactive l'ombre du conteneur.
final bool disableShadow;

// ==========================================================================
// PRÉSENTATION
// ==========================================================================

/// Affiche des séparateurs entre les actions.
final bool showDividers;

// ==========================================================================
// COPY WITH
// ==========================================================================

/// Crée une copie avec les propriétés modifiées.
///
/// Pour les propriétés nullables, une valeur omise conserve la valeur
/// actuelle. Pour remettre explicitement une propriété à null, utiliser
/// [copyWithNullable].
GlassMenuConfig copyWith({
GlassMenuType? type,
Color? backgroundColor,
double? backgroundOpacity,
Gradient? gradient,
Color? foregroundColor,
Color? borderColor,
double? borderWidth,
double? borderRadius,
double? elevation,
GlassStyle? glassStyle,
EdgeInsetsGeometry? padding,
EdgeInsetsGeometry? itemPadding,
double? minWidth,
double? maxWidth,
double? width,
double? maxHeight,
GlassMenuSide? side,
GlassMenuAlignment? alignment,
Offset? offset,
bool? openBelowTrigger,
bool? slideDownAnimation,
bool? closeOnItemTap,
bool? closeOnOutsideTap,
bool? enableAnimation,
Duration? animationDuration,
bool? disableBackdropEffects,
bool? disableShadow,
bool? showDividers,
double? itemSpacing,
}) {
return GlassMenuConfig(
type: type ?? this.type,
backgroundColor: backgroundColor ?? this.backgroundColor,
backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
gradient: gradient ?? this.gradient,
foregroundColor: foregroundColor ?? this.foregroundColor,
borderColor: borderColor ?? this.borderColor,
borderWidth: borderWidth ?? this.borderWidth,
borderRadius: borderRadius ?? this.borderRadius,
elevation: elevation ?? this.elevation,
glassStyle: glassStyle ?? this.glassStyle,
padding: padding ?? this.padding,
itemPadding: itemPadding ?? this.itemPadding,
minWidth: minWidth ?? this.minWidth,
maxWidth: maxWidth ?? this.maxWidth,
width: width ?? this.width,
maxHeight: maxHeight ?? this.maxHeight,
side: side ?? this.side,
alignment: alignment ?? this.alignment,
offset: offset ?? this.offset,
openBelowTrigger: openBelowTrigger ?? this.openBelowTrigger,
slideDownAnimation: slideDownAnimation ?? this.slideDownAnimation,
closeOnItemTap: closeOnItemTap ?? this.closeOnItemTap,
closeOnOutsideTap: closeOnOutsideTap ?? this.closeOnOutsideTap,
enableAnimation: enableAnimation ?? this.enableAnimation,
animationDuration: animationDuration ?? this.animationDuration,
disableBackdropEffects:
disableBackdropEffects ?? this.disableBackdropEffects,
disableShadow: disableShadow ?? this.disableShadow,
showDividers: showDividers ?? this.showDividers,
itemSpacing: itemSpacing ?? this.itemSpacing,
);
}

/// Copie permettant également de réinitialiser les propriétés nullables.
///
/// Les indicateurs [clearBackgroundColor], [clearGradient],
/// [clearForegroundColor], [clearBorderColor], [clearGlassStyle],
/// [clearWidth] et [clearMaxHeight] permettent de réinitialiser
/// explicitement les propriétés correspondantes.
GlassMenuConfig copyWithNullable({
GlassMenuType? type,
Color? backgroundColor,
bool clearBackgroundColor = false,
double? backgroundOpacity,
Gradient? gradient,
bool clearGradient = false,
Color? foregroundColor,
bool clearForegroundColor = false,
Color? borderColor,
bool clearBorderColor = false,
double? borderWidth,
double? borderRadius,
double? elevation,
GlassStyle? glassStyle,
bool clearGlassStyle = false,
EdgeInsetsGeometry? padding,
EdgeInsetsGeometry? itemPadding,
double? minWidth,
double? maxWidth,
double? width,
bool clearWidth = false,
double? maxHeight,
bool clearMaxHeight = false,
GlassMenuSide? side,
GlassMenuAlignment? alignment,
Offset? offset,
bool? closeOnItemTap,
bool? closeOnOutsideTap,
bool? enableAnimation,
Duration? animationDuration,
bool? disableBackdropEffects,
bool? disableShadow,
bool? showDividers,
double? itemSpacing,
}) {
return GlassMenuConfig(
type: type ?? this.type,
backgroundColor: clearBackgroundColor
? null
: backgroundColor ?? this.backgroundColor,
backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
gradient: clearGradient ? null : gradient ?? this.gradient,
foregroundColor: clearForegroundColor
? null
: foregroundColor ?? this.foregroundColor,
borderColor: clearBorderColor
? null
: borderColor ?? this.borderColor,
borderWidth: borderWidth ?? this.borderWidth,
borderRadius: borderRadius ?? this.borderRadius,
elevation: elevation ?? this.elevation,
glassStyle: clearGlassStyle ? null : glassStyle ?? this.glassStyle,
padding: padding ?? this.padding,
itemPadding: itemPadding ?? this.itemPadding,
minWidth: minWidth ?? this.minWidth,
maxWidth: maxWidth ?? this.maxWidth,
width: clearWidth ? null : width ?? this.width,
maxHeight: clearMaxHeight ? null : maxHeight ?? this.maxHeight,
side: side ?? this.side,
alignment: alignment ?? this.alignment,
offset: offset ?? this.offset,
closeOnItemTap: closeOnItemTap ?? this.closeOnItemTap,
closeOnOutsideTap: closeOnOutsideTap ?? this.closeOnOutsideTap,
enableAnimation: enableAnimation ?? this.enableAnimation,
animationDuration: animationDuration ?? this.animationDuration,
disableBackdropEffects:
disableBackdropEffects ?? this.disableBackdropEffects,
disableShadow: disableShadow ?? this.disableShadow,
showDividers: showDividers ?? this.showDividers,
itemSpacing: itemSpacing ?? this.itemSpacing,
);
}
}
