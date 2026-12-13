library;

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/models/appearance_input_settings.dart';

/// ============================================================================
/// APPEARANCE INPUT → GLASS INPUT STYLE
/// ============================================================================
///
/// Convertit les paramètres d'apparence d'un input en [GlassInputStyle].
///
/// Cette extension centralise la correspondance entre :
/// AppearanceInputSettings → GlassInputStyle
///
/// Les valeurs `effective*` sont utilisées afin que les désactivations
/// configurées dans l'apparence soient réellement appliquées au composant.
extension AppearanceInputToGlassStyle on AppearanceInputSettings {
  /// Convertit les réglages d'apparence d'un input en `GlassInputStyle`.
  GlassInputStyle toGlassStyle() {
    return GlassInputStyle(
      // ----------------------------------------------------------------------
      // LAYOUT
      // ----------------------------------------------------------------------
      // Hauteur du champ, paddings et typo.
      fieldHeight: effectiveFieldHeight,
      horizontalPadding: effectiveHorizontalPadding,
      verticalPadding: effectiveVerticalPadding,
      borderRadius: effectiveBorderRadius,
      fontSize: effectiveFontSize,

      // ----------------------------------------------------------------------
      // OFFSETS
      // ----------------------------------------------------------------------
      // Décalages fins du texte / hint (exposés pour corriger le centrage optique).
      textOffsetY: effectiveTextOffsetY,
      hintOffsetY: effectiveHintOffsetY,
      textOffsetX: effectiveTextOffsetX,

      // ----------------------------------------------------------------------
      // SURFACE GLASS
      // ----------------------------------------------------------------------
      // Effet de flou et opacité du fond verre.
      blur: effectiveBlur,
      enableBlur: enableBlur && enabled,
      backgroundOpacity: effectiveBackgroundOpacity,

      // ----------------------------------------------------------------------
      // BORDURE
      // ----------------------------------------------------------------------
      // Bordure verre autour du champ.
      enableBorder: enableBorder && enabled,
      borderOpacity: effectiveBorderOpacity,
      borderWidth: effectiveBorderWidth,

      // ----------------------------------------------------------------------
      // OMBRE
      // ----------------------------------------------------------------------
      // Ombre portée du champ.
      enableShadow: enableShadow && enabled,
      shadowOpacity: effectiveShadowOpacity,
      shadowBlur: effectiveShadowBlur,
      shadowOffsetY: effectiveShadowOffsetY,

      // ----------------------------------------------------------------------
      // INTERACTION
      // ----------------------------------------------------------------------
      // État activé et effet hover.
      enabled: enabled,
      enableHover: enableHover && enabled,
      hoverLift: effectiveHoverLift,

      // ----------------------------------------------------------------------
      // SHAPE
      // ----------------------------------------------------------------------
      // AppearanceInputSettings ne possède actuellement pas de paramètre `shape`.
      // On conserve donc la forme par défaut de GlassInputStyle (squareRounded).
    );
  }
}
