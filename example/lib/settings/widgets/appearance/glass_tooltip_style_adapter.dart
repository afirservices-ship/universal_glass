library;

import 'package:universal_glass/glass.dart';

import 'models/appearance_tooltip_settings.dart';

/// ============================================================================
/// APPEARANCE TOOLTIP → GLASS EFFECTS
/// ============================================================================
///
/// Convertit les paramètres visuels d'un Tooltip en [GlassEffects].
///
/// La palette active est fournie par l'appelant afin de respecter la chaîne :
///
/// GlassTheme → GlassColorPalette → Tooltip → GlassEffects
///
/// Les paramètres de layout et de comportement du Tooltip restent exposés
/// séparément.

/// Convertit les réglages d'apparence d'un Tooltip en `GlassEffects`.
extension AppearanceTooltipSettingsExtension on AppearanceTooltipSettings {
  GlassEffects toGlassEffects(GlassColorPalette colors) {
    return GlassEffects.fromTheme(
      colors,
      blur: effectiveBlur,
      bgBlur: effectiveBlur,
      surfaceOpacity: effectiveBackgroundOpacity,
      borderRadius: effectiveBorderRadius,
      enableBorder: enableBorder,
      borderOpacity: effectiveBorderOpacity,
      borderWidth: effectiveBorderWidth,
      enableShadow: enableShadow,
      shadowOpacity: effectiveShadowOpacity,
      shadowBlur: effectiveShadowBlur,
      shadowOffsetY: effectiveShadowOffsetY,
    );
  }

  // ==========================================================================
  // LAYOUT
  // ==========================================================================

  /// Padding horizontal effectivement appliqué au Tooltip.
  double get tooltipHorizontalPadding => effectiveHorizontalPadding;

  /// Padding vertical effectivement appliqué au Tooltip.
  double get tooltipVerticalPadding => effectiveVerticalPadding;

  /// Largeur maximale effectivement appliquée au Tooltip.
  double get tooltipMaxWidth => effectiveMaxWidth;

  // ==========================================================================
  // BEHAVIOR
  // ==========================================================================

  /// Durée d'attente avant l'affichage du Tooltip.
  double get tooltipWaitDuration => effectiveWaitDuration;

  /// Durée d'affichage du Tooltip.
  double get tooltipShowDuration => effectiveShowDuration;
}
