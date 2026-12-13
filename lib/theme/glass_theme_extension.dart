import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';

@immutable
class GlassThemeExtension extends ThemeExtension<GlassThemeExtension> {
  const GlassThemeExtension({required this.palette, required this.mode});
  final GlassColorPalette palette;
  final AppThemeMode mode;

  @override
  GlassThemeExtension copyWith({
    GlassColorPalette? palette,
    AppThemeMode? mode,
  }) {
    return GlassThemeExtension(
      palette: palette ?? this.palette,
      mode: mode ?? this.mode,
    );
  }

  @override
  GlassThemeExtension lerp(
    ThemeExtension<GlassThemeExtension>? other,
    double t,
  ) => this;
}
