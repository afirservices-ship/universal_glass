import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../enums/glass_enums.dart';
import '../theme/glass_effects.dart';
import '../utils/glass_button_style.dart';
import '../utils/glass_control_transform.dart';
import 'glass_button_state.dart';

/// ============================================================================
/// GLASS BUTTON
/// ============================================================================
///
/// Bouton générique du package Universal Glass.
///
/// Caractéristiques :
/// - preset Midnight appliqué par défaut ;
/// - effets personnalisables ;
/// - couleur de fond personnalisable ;
/// - icône principale et secondaire ;
/// - bulle d'icône facultative ;
/// - indicateur de chargement ;
/// - sous-libellé ;
/// - infobulle facultative ;
/// - transformations Glass ;
/// - gestion des interactions et de l'état désactivé ;
/// - dimensions minimales et maximales personnalisables.
///
/// Les effets Midnight sont utilisés uniquement lorsqu'aucun effet
/// personnalisé n'est fourni.
class GlassButton extends ConsumerStatefulWidget {
  const GlassButton({
    super.key,
    this.buttonStyle,
    this.child,
    this.effects,
    this.shape = GlassShapeType.pill,
    required this.onTap,
    this.width,
    this.minWidth,
    this.maxWidth,
    this.height = 50.0,
    this.style = GlassStyle.transparentAqua,
    this.borderRadius = 35.0,
    this.label,
    this.leadingIcon,
    this.leadingIconColor,
    this.leadingIconScale = 60.0,
    this.leadingIconIsActive = false,
    this.onLeadingIconTap,
    this.trailingIcon,
    this.trailingIconColor,
    this.trailingIconTurns = 0.0,
    this.trailingIconAnimationDuration = const Duration(milliseconds: 180),
    this.fontSize,
    this.showSpinner = false,
    this.replaceIcon = false,
    this.spinnerPosition = SpinnerPosition.left,
    this.subLabel,
    this.subLabelStyle,
    this.subLabelSpacing = 6.0,
    this.textColor,
    this.textStyle,
    this.spinnerColor,
    this.enabled = true,
    this.onlyIcon = false,
    this.useIconBubble = false,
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
    this.transform,
  });

  // ===========================================================================
  // STYLE
  // ===========================================================================

  /// Style personnalisé du bouton.
  final GlassButtonStyle? buttonStyle;

  /// Contenu personnalisé.
  ///
  /// Lorsqu'il est renseigné, remplace le contenu dynamique du bouton.
  final Widget? child;

  /// Effets visuels personnalisés.
  ///
  /// Si cette propriété est null, le preset Midnight est utilisé.
  final GlassEffects? effects;

  /// Forme du bouton.
  final GlassShapeType shape;

  /// Style Glass utilisé pour le rendu.
  final GlassStyle style;

  /// Rayon des angles.
  final double borderRadius;

  /// Transformation visuelle personnalisée.
  final GlassControlTransform? transform;

  // ===========================================================================
  // DIMENSIONS
  // ===========================================================================

  /// Largeur explicite du bouton.
  ///
  /// Lorsqu'elle est renseignée, cette valeur définit sa largeur.
  final double? width;

  /// Largeur minimale du bouton.
  ///
  /// Permet notamment d'éviter qu'un bouton soit trop étroit.
  final double? minWidth;

  /// Largeur maximale du bouton.
  ///
  /// Permet de limiter son extension dans son parent.
  final double? maxWidth;

  /// Hauteur du bouton.
  final double? height;

  // ===========================================================================
  // CONTENU
  // ===========================================================================

  /// Contenu textuel du bouton.
  final String? label;

  /// Icône principale.
  final IconData? leadingIcon;

  /// Couleur de l'icône principale.
  final Color? leadingIconColor;

  /// Échelle de l'icône principale en pourcentage.
  final double leadingIconScale;

  /// Indique si l'icône principale est active.
  final bool leadingIconIsActive;

  /// Action indépendante de l'icône principale.
  final VoidCallback? onLeadingIconTap;

  /// Icône secondaire.
  final IconData? trailingIcon;

  /// Couleur de l'icône secondaire.
  final Color? trailingIconColor;

  /// Rotation de l'icône secondaire.
  final double trailingIconTurns;

  /// Durée de rotation de l'icône secondaire.
  final Duration trailingIconAnimationDuration;

  /// Taille du texte.
  final double? fontSize;

  /// Couleur du texte.
  final Color? textColor;

  /// Style du texte.
  final TextStyle? textStyle;

  // ===========================================================================
  // CHARGEMENT
  // ===========================================================================

  /// Affiche un indicateur de chargement.
  final bool showSpinner;

  /// Remplace l'icône principale par le chargement.
  final bool replaceIcon;

  /// Position de l'indicateur de chargement.
  final SpinnerPosition spinnerPosition;

  /// Couleur de l'indicateur de chargement.
  final Color? spinnerColor;

  // ===========================================================================
  // SOUS-LIBELLÉ
  // ===========================================================================

  /// Texte complémentaire sous le bouton.
  final String? subLabel;

  /// Style du sous-libellé.
  final TextStyle? subLabelStyle;

  /// Espacement entre le bouton et le sous-libellé.
  final double subLabelSpacing;

  // ===========================================================================
  // ICÔNE ET BULLE
  // ===========================================================================

  /// Affiche uniquement l'icône.
  final bool onlyIcon;

  /// Utilise une bulle Glass autour de l'icône.
  final bool useIconBubble;

  /// Position de l'icône principale.
  final GlassButtonIconPosition iconPosition;

  /// Rapport entre la hauteur et la taille de la bulle.
  final double bubbleRatio;

  /// Rapport entre la bulle et la taille de son icône.
  final double iconRatio;

  /// Active l'effet lumineux.
  final bool showGlow;

  /// Couleur personnalisée de l'effet lumineux.
  final Color? glowColor;

  /// Utilise le rendu teinté de l'icône.
  final bool useTintedIcon;

  // ===========================================================================
  // COULEURS
  // ===========================================================================

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  // ===========================================================================
  // INTERACTIONS
  // ===========================================================================

  /// Action principale du bouton.
  final VoidCallback onTap;

  /// Active ou désactive le bouton.
  final bool enabled;

  // ===========================================================================
  // INFOBULLE
  // ===========================================================================

  /// Titre de l'infobulle.
  final String? tooltipTitle;

  /// Description de l'infobulle.
  final String? tooltipBody;

  /// Type d'icône de l'infobulle.
  final GlassTooltipIcon tooltipIconType;

  /// Position de l'infobulle.
  final GlassTooltipPosition tooltipPosition;

  /// Autorise l'affichage de l'infobulle.
  final bool showTooltip;

  @override
  ConsumerState<GlassButton> createState() => GlassButtonState();
}
