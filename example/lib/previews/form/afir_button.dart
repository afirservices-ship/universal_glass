import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'afir_button_state.dart';

/// ============================================================================
/// AFIR BUTTON
/// ============================================================================
///
/// Bouton applicatif basé sur GlassButton.
///
/// Responsabilités :
/// - exposer le style Universal Glass et Appearance ;
/// - déléguer le rendu à AfirButtonState ;
/// - permettre une icône principale et une icône secondaire à droite ;
/// - animer la rotation de l'icône secondaire ;
/// - gérer les dimensions minimales et maximales ;
/// - conserver les paramètres visuels et comportementaux existants.
class AfirButton extends ConsumerStatefulWidget {
const AfirButton({
super.key,
this.buttonStyle,
this.child,
this.label,
this.leadingIcon,
this.leadingIconColor,
this.leadingIconScale,
this.leadingIconIsActive = false,
this.onLeadingIconTap,
this.trailingIcon,
this.trailingIconColor,
this.trailingIconTurns = 0.0,
this.trailingIconAnimationDuration =
const Duration(milliseconds: 180),
this.fontSize,
this.effects,
this.shape = GlassShapeType.pill,
this.style,
this.borderRadius,
this.textColor,
this.textStyle,
this.spinnerColor,
this.width,
this.minWidth,
this.maxWidth,
this.height,
required this.onTap,
this.enabled = true,
this.showSpinner = false,
this.replaceIcon = false,
this.spinnerPosition = SpinnerPosition.left,
this.subLabel,
this.subLabelStyle,
this.subLabelSpacing = 6.0,
this.onlyIcon = false,
this.useIconBubble = true,
this.iconPosition = GlassButtonIconPosition.left,
this.bubbleRatio = 0.60,
this.iconRatio = 0.66,
this.showGlow = true,
this.glowColor,
this.useTintedIcon = true,
this.backgroundColor,
this.tooltipTitle,
this.tooltipBody,
this.tooltipIconType = GlassTooltipIcon.info,
this.tooltipPosition = GlassTooltipPosition.top,
this.showTooltip = true,
});

// ===========================================================================
// STYLE
// ===========================================================================

/// Style complet branché sur Appearance.
///
/// Lorsqu'il est fourni, il est prioritaire sur le style du profil actif.
final GlassButtonStyle? buttonStyle;

/// Contenu personnalisé du bouton.
final Widget? child;

/// Libellé principal.
final String? label;

// ===========================================================================
// ICÔNE PRINCIPALE
// ===========================================================================

/// Icône principale, généralement affichée à gauche.
final IconData? leadingIcon;

/// Couleur de l'icône principale.
final Color? leadingIconColor;

/// Échelle de l'icône principale.
final double? leadingIconScale;

/// Indique si l'icône principale est active.
final bool leadingIconIsActive;

/// Callback facultatif de l'icône principale.
final VoidCallback? onLeadingIconTap;

// ===========================================================================
// ICÔNE SECONDAIRE
// ===========================================================================

/// Icône secondaire affichée à droite du contenu.
///
/// Exemple : `Icons.keyboard_arrow_down_rounded` pour un menu déroulant.
final IconData? trailingIcon;

/// Couleur facultative de l'icône secondaire.
final Color? trailingIconColor;

/// Nombre de tours de l'icône secondaire.
///
/// Valeurs usuelles :
/// - `0.0` : position initiale ;
/// - `0.5` : rotation de 180 degrés ;
/// - `1.0` : rotation complète de 360 degrés.
///
/// Pour inverser une flèche vers le haut et vers le bas, utiliser
/// `0.0` lorsque le menu est fermé et `0.5` lorsqu'il est ouvert.
final double trailingIconTurns;

/// Durée de l'animation de rotation de l'icône secondaire.
final Duration trailingIconAnimationDuration;

// ===========================================================================
// TYPOGRAPHIE
// ===========================================================================

/// Taille du texte.
final double? fontSize;

/// Couleur du texte.
final Color? textColor;

/// Style typographique personnalisé.
final TextStyle? textStyle;

// ===========================================================================
// EFFETS ET APPARENCE
// ===========================================================================

/// Effets visuels personnalisés.
final GlassEffects? effects;

/// Forme du bouton.
final GlassShapeType shape;

/// Style Glass facultatif.
final GlassStyle? style;

/// Rayon des bordures.
final double? borderRadius;

/// Couleur de fond facultative.
final Color? backgroundColor;

/// Active l'effet lumineux.
final bool showGlow;

/// Couleur de l'effet lumineux.
final Color? glowColor;

/// Active la coloration de l'icône selon le style Glass.
final bool useTintedIcon;

// ===========================================================================
// DIMENSIONS
// ===========================================================================

/// Largeur explicite du bouton.
final double? width;

/// Largeur minimale du bouton.
///
/// Si null :
/// - 120 px pour un bouton classique ;
/// - 40 px pour un bouton `onlyIcon`.
final double? minWidth;

/// Largeur maximale du bouton.
///
/// Si null, aucune limite maximale personnalisée n'est imposée.
final double? maxWidth;

/// Hauteur du bouton.
final double? height;

// ===========================================================================
// CHARGEMENT
// ===========================================================================

/// Couleur de l'indicateur de chargement.
final Color? spinnerColor;

/// Affiche un indicateur de chargement.
final bool showSpinner;

/// Remplace l'icône principale pendant le chargement.
final bool replaceIcon;

/// Position de l'indicateur de chargement.
final SpinnerPosition spinnerPosition;

// ===========================================================================
// INTERACTIONS
// ===========================================================================

/// Action principale.
final VoidCallback onTap;

/// Indique si le bouton est activé.
final bool enabled;

// ===========================================================================
// SOUS-LIBELLÉ
// ===========================================================================

/// Texte secondaire.
final String? subLabel;

/// Style du texte secondaire.
final TextStyle? subLabelStyle;

/// Espacement entre le libellé principal et le texte secondaire.
final double subLabelSpacing;

// ===========================================================================
// ICÔNE ET BULLE
// ===========================================================================

/// Affiche uniquement l'icône.
final bool onlyIcon;

/// Active ou désactive la bulle de l'icône.
final bool useIconBubble;

/// Position de l'icône principale.
final GlassButtonIconPosition iconPosition;

/// Proportion de la bulle.
final double bubbleRatio;

/// Proportion de l'icône dans sa bulle.
final double iconRatio;

// ===========================================================================
// INFOBULLE
// ===========================================================================

/// Titre de l'infobulle.
final String? tooltipTitle;

/// Contenu de l'infobulle.
final String? tooltipBody;

/// Type d'icône de l'infobulle.
final GlassTooltipIcon tooltipIconType;

/// Position de l'infobulle.
final GlassTooltipPosition tooltipPosition;

/// Active l'infobulle.
final bool showTooltip;

@override
ConsumerState<AfirButton> createState() => AfirButtonState();
}
