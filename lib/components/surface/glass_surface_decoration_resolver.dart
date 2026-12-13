import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'glass_surface_config.dart';
import 'glass_surface_resolved_tokens.dart';
import 'resolvers/glass_classic_sb_resolver.dart';
import 'resolvers/glass_transparent_resolver.dart';
import 'resolvers/glass_opaque_resolver.dart';

class GlassSurfaceDecorationResolver {
  const GlassSurfaceDecorationResolver._();

  static BoxDecoration resolve({
    required GlassSurfaceConfig config,
    required GlassSurfaceResolvedTokens tokens,
    required List<Color> gradientColors,
    required List<double>? gradientStops,
    required Border? border,
    required List<BoxShadow> shadows,
    required Color tintColor,
    required Color primary,
  }) {
    if (config.style == GlassStyle.classicSb) {
      return GlassClassicSbResolver.resolve(
        tokens: tokens,
        config: config,
        border: border,
        shadows: shadows,
      );
    }
    if (config.isTransparent) {
      return GlassTransparentResolver.resolve(
        tokens: tokens,
        config: config,
        gradientColors: gradientColors,
        gradientStops: gradientStops,
        border: border,
        shadows: shadows,
        tintColor: tintColor,
      );
    }
    return GlassOpaqueResolver.resolve(
      tokens: tokens,
      config: config,
      gradientColors: gradientColors,
      gradientStops: gradientStops,
      border: border,
      shadows: shadows,
      primary: primary,
    );
  }
}
