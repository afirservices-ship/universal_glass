library;

import 'dart:ui';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/models/appearance_button_settings.dart';

extension AppearanceButtonToGlassStyle on AppearanceButtonSettings {
  GlassButtonStyle toGlassStyle() {
    return GlassButtonStyle(
      // LAYOUT - tes effective* qui fixent le bug carousel
      height: effectiveHeight,
      width: effectiveWidth,
      borderRadius: effectiveBorderRadius,
      fontSize: effectiveFontSize,

      // ICON
      leadingIconScale: effectiveLeadingIconScale,
      bubbleRatio: effectiveBubbleRatio,
      iconRatio: effectiveIconRatio,

      // SURFACE
      blur: effectiveBlur,
      enableBlur: enableBlur && enabled,
      backgroundOpacity: effectiveBackgroundOpacity,

      // BORDURE
      enableBorder: enableBorder && enabled,
      borderOpacity: effectiveBorderOpacity,
      borderWidth: effectiveBorderWidth,

      // OMBRE
      enableShadow: enableShadow && enabled,
      shadowOpacity: effectiveShadowOpacity,
      shadowBlur: effectiveShadowBlur,
      shadowOffsetY: effectiveShadowOffsetY,

      // INTERACTION
      enabled: enabled,
      enableHover: enableHover && enabled,
      hoverLift: effectiveHoverLift,

      // SHAPE - tu n'as pas de shape dans Appearance, on garde pill
      shape: GlassShapeType.pill,
    );
  }

  // Pour GlassAction avec couleur (primary / destructive)
  GlassButtonStyle toGlassStyleWithTint(Color? tint) {
    return toGlassStyle().copyWith(backgroundColor: tint);
  }
}