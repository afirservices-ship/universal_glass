import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/settings/widgets/appearance/appearance_button_to_glass_style.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';


import 'afir_button.dart';

/// ============================================================================
/// AFIR BUTTON STATE
/// ============================================================================
///
/// Résout le style du bouton à partir du profil d'apparence actif et du thème
/// Universal Glass.
///
/// Responsabilités :
/// - récupérer le profil Appearance actif ;
/// - conserver les propriétés visuelles définies dans AppearanceButtonSettings ;
/// - appliquer le style Glass actif du thème Universal Glass ;
/// - préserver les personnalisations locales ;
/// - utiliser Midnight lorsque aucun effet personnalisé n'est fourni ;
/// - résoudre automatiquement les couleurs du texte, des icônes et du spinner
///   à partir du dégradé effectif du bouton ;
/// - transmettre les dimensions et les interactions à GlassButton.
class AfirButtonState extends ConsumerState<AfirButton> {
@override
Widget build(BuildContext context) {
// =========================================================================
// THÈME UNIVERSAL GLASS
// =========================================================================


final glassTheme = ref.watch(glassThemeProvider);

// =========================================================================
// PROFIL APPEARANCE ACTIF
// =========================================================================

final mode = glassTheme.themeMode;

final settings = ref.watch(
  appearanceProfileProvider(mode),
);

final AppearanceButtonSettings button = settings.button;

// =========================================================================
// RÉSOLUTION DU STYLE APPEARANCE
// =========================================================================

final GlassButtonStyle baseStyle =
    widget.buttonStyle ?? button.toGlassStyle();

final GlassButtonStyle effectiveStyle = baseStyle.copyWith(
  height: widget.height,
  width: widget.width,
  borderRadius: widget.borderRadius,
  fontSize: widget.fontSize,
  leadingIconScale: widget.leadingIconScale,
  bubbleRatio: widget.bubbleRatio,
  iconRatio: widget.iconRatio,
  backgroundColor: widget.backgroundColor,
);

// =========================================================================
// EFFETS GLASS
// =========================================================================

/// Priorité des effets :
/// 1. effets personnalisés transmis au AfirButton ;
/// 2. preset Midnight par défaut.
///
/// Le thème Appearance continue de déterminer les paramètres du style
/// du bouton. Le preset Midnight fournit ici le dégradé et les effets
/// visuels de base lorsque l'utilisateur ne personnalise pas les effets.
final GlassEffects effectiveEffects =
    widget.effects ??
    GlassGradientPresets.effectsFor(
      GlassGradientPresets.midnight,
    );

// =========================================================================
// COULEURS DU BOUTON
// =========================================================================

// On utilise le dégradé réellement transmis au rendu Glass.
final List<Color> buttonGradient = effectiveEffects.bgGradient;

// =========================================================================
// TEXTE
// =========================================================================

// Priorité :
// 1. couleur du TextStyle personnalisé ;
// 2. textColor personnalisé ;
// 3. couleur automatique calculée depuis le dégradé.
final Color effectiveTextColor =
    widget.textStyle?.color ??
    widget.textColor ??
    GlassGradientPresets.textColorFor(
      buttonGradient,
      fallback: Colors.white,
    );

final TextStyle? effectiveTextStyle = widget.textStyle?.copyWith(
  color: effectiveTextColor,
);

// =========================================================================
// ICÔNE PRINCIPALE
// =========================================================================

final Color effectiveLeadingIconColor =
    widget.leadingIconColor ??
    GlassGradientPresets.iconColorFor(
      buttonGradient,
    );

// =========================================================================
// ICÔNE SECONDAIRE
// =========================================================================

final Color? effectiveTrailingIconColor =
    widget.trailingIcon == null
        ? widget.trailingIconColor
        : widget.trailingIconColor ??
            GlassGradientPresets.iconColorFor(
              buttonGradient,
            );

// =========================================================================
// SPINNER
// =========================================================================

final Color effectiveSpinnerColor =
    widget.spinnerColor ??
    GlassGradientPresets.spinnerColorFor(
      buttonGradient,
    );

// =========================================================================
// STYLE UNIVERSAL GLASS
// =========================================================================

final GlassStyle effectiveGlassStyle =
    widget.style ?? glassTheme.glassStyle;

// =========================================================================
// OPTIONS EFFECTIVES
// =========================================================================

final bool effectiveEnabled =
    widget.enabled && effectiveStyle.enabled;

final bool effectiveUseIconBubble =
    widget.useIconBubble && button.effectiveUseIconBubble;

final bool effectiveShowGlow =
    widget.showGlow && button.effectiveGlowOpacity > 0;

final bool effectiveUseTintedIcon =
    widget.useTintedIcon && button.effectiveUseTintedIcon;

// =========================================================================
// BOUTON
// =========================================================================

final Widget buttonWidget = RepaintBoundary(
  child: GlassButton(
    key: ValueKey(
      '${button.hashCode}_'
      '${effectiveStyle.borderRadius}_'
      '${effectiveStyle.blur}_'
      '${effectiveGlassStyle.name}',
    ),

    // ---------------------------------------------------------------------
    // STYLE ET RENDU GLASS
    // ---------------------------------------------------------------------

    buttonStyle: effectiveStyle,
    effects: effectiveEffects,
    style: effectiveGlassStyle,

    // ---------------------------------------------------------------------
    // DIMENSIONS
    // ---------------------------------------------------------------------

    width: widget.width,
    minWidth: widget.minWidth ??
        (widget.onlyIcon ? 40.0 : 120.0),
    maxWidth: widget.maxWidth,

    // ---------------------------------------------------------------------
    // CONTENU ET INTERACTIONS
    // ---------------------------------------------------------------------

    
    label: widget.label,
    leadingIcon: widget.leadingIcon,
    leadingIconColor: effectiveLeadingIconColor,
    leadingIconScale: widget.leadingIconScale ?? 60.0,
    leadingIconIsActive: widget.leadingIconIsActive,
    onLeadingIconTap: widget.onLeadingIconTap,

    // ---------------------------------------------------------------------
    // ICÔNE SECONDAIRE ET ROTATION
    // ---------------------------------------------------------------------

    trailingIcon: widget.trailingIcon,
    trailingIconColor: effectiveTrailingIconColor,
    trailingIconTurns: widget.trailingIconTurns,
    trailingIconAnimationDuration:
        widget.trailingIconAnimationDuration,

    // ---------------------------------------------------------------------
    // TEXTE ET ACTION
    // ---------------------------------------------------------------------

    fontSize: widget.fontSize,
    textColor: effectiveTextColor,
    textStyle: effectiveTextStyle,
    onTap: widget.onTap,
    enabled: effectiveEnabled,

    // ---------------------------------------------------------------------
    // INDICATEUR DE CHARGEMENT
    // ---------------------------------------------------------------------

    spinnerColor: effectiveSpinnerColor,
    showSpinner: widget.showSpinner,
    replaceIcon: widget.replaceIcon,
    spinnerPosition: widget.spinnerPosition,

    // ---------------------------------------------------------------------
    // TEXTE SECONDAIRE
    // ---------------------------------------------------------------------

    subLabel: widget.subLabel,
    subLabelStyle: widget.subLabelStyle,
    subLabelSpacing: widget.subLabelSpacing,

    // ---------------------------------------------------------------------
    // APPARENCE DES ICÔNES
    // ---------------------------------------------------------------------

    onlyIcon: widget.onlyIcon,
    useIconBubble: effectiveUseIconBubble,
    iconPosition: widget.iconPosition,
    bubbleRatio: widget.bubbleRatio,
    iconRatio: widget.iconRatio,

    // ---------------------------------------------------------------------
    // EFFETS VISUELS
    // ---------------------------------------------------------------------

    showGlow: effectiveShowGlow,
    glowColor: widget.glowColor,
    useTintedIcon: effectiveUseTintedIcon,
    backgroundColor: widget.backgroundColor,

    // ---------------------------------------------------------------------
    // INFOBULLE
    // ---------------------------------------------------------------------

    tooltipTitle: widget.tooltipTitle,
    tooltipBody: widget.tooltipBody,
    tooltipIconType: widget.tooltipIconType,
    tooltipPosition: widget.tooltipPosition,
    showTooltip: widget.showTooltip,
    child: widget.child,
  ),
);

// =========================================================================
// LAYOUT SCOPE
// =========================================================================

final existingLayout = GlassLayoutScope.maybeOf(context);

if (existingLayout != null) {
  return buttonWidget;
}

return GlassLayoutScope(
  child: buttonWidget,
);


}
}
