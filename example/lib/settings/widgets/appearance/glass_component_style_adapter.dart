library;

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/models/appearance_component_settings.dart';

/// ============================================================================
/// GLASS COMPONENT STYLE ADAPTER
/// ============================================================================
///
/// Adaptateur entre les réglages d'apparence d'un composant et le moteur
/// `GlassEffects` de Universal Glass.
///
/// La palette active est toujours fournie par l'extérieur afin de respecter
/// la chaîne :
///
/// GlassTheme → GlassColorPalette → composant → GlassEffects
///
/// Aucun gradient ni aucune couleur de surface ne sont reconstruits ici.

/// Convertit les réglages d'un composant en `GlassEffects`.
extension AppearanceComponentToGlassEffects on AppearanceComponentSettings {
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
}
