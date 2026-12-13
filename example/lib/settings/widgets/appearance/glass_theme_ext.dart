import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

extension GlassBuildContext on BuildContext {
  GlassColorPalette get glassPalette {
    // Lis depuis ton provider Riverpod / ou ThemeExtension
    // Si tu utilises Riverpod :
    // return ref.read(appearanceProfilesProvider).palette;
    // Sinon depuis Theme :
    return Theme.of(this).extension<GlassThemeExtension>()!.palette;
  }

  AppThemeMode get glassMode =>
      Theme.of(this).extension<GlassThemeExtension>()!.mode;
}
