library;

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/models/appearance_form_settings.dart';


extension AppearanceFormSettingsExtension on AppearanceFormSettings {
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

  double get formFieldSpacing => effectiveFieldSpacing;
  double get formSectionSpacing => effectiveSectionSpacing;
  double get formActionsSpacing => effectiveActionsSpacing;
  double get formHorizontalPadding => effectiveHorizontalPadding;
  double get formVerticalPadding => effectiveVerticalPadding;
}