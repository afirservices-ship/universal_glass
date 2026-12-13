library;

import 'package:universal_glass/glass.dart';

import 'models/appearance_toast_settings.dart';

/// ============================================================================
/// APPEARANCE TOAST → GLASS EFFECTS
/// ============================================================================
///
/// Convertit les paramètres visuels d'un Toast en [GlassEffects].
///
/// La palette active est fournie par l'appelant afin de respecter la chaîne :
///
/// GlassTheme → GlassColorPalette → Toast → GlassEffects
///
/// Les paramètres de layout et de comportement du Toast restent exposés
/// séparément.

/// Convertit les réglages d'apparence d'un Toast en `GlassEffects`.
extension AppearanceToastSettingsExtension on AppearanceToastSettings {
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

  /// Padding horizontal effectivement appliqué au Toast.
  double get toastHorizontalPadding => effectiveHorizontalPadding;

  /// Padding vertical effectivement appliqué au Toast.
  double get toastVerticalPadding => effectiveVerticalPadding;

  /// Largeur maximale effectivement appliquée au Toast.
  double get toastMaxWidth => effectiveMaxWidth;

  // ==========================================================================
  // BEHAVIOR
  // ==========================================================================

  /// Durée effective d'affichage du Toast.
  double get toastDuration => effectiveDuration;
}
