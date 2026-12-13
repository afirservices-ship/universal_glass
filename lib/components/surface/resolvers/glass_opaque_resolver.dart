import 'package:flutter/material.dart';
import 'package:universal_glass/constants/app_constants.dart';
import '../glass_surface_config.dart';
import '../glass_surface_resolved_tokens.dart';

class GlassOpaqueResolver {
  const GlassOpaqueResolver._();
  static BoxDecoration resolve({
    required GlassSurfaceResolvedTokens tokens,
    required GlassSurfaceConfig config,
    required List<Color> gradientColors,
    required List<double>? gradientStops,
    required Border? border,
    required List<BoxShadow> shadows,
    required Color
    primary, // on l'ignore pour le fond, on garde que pour glow si besoin
  }) {
    final palette = config.theme.palette;

    // FOND = TOUJOURS surface sombre, jamais primary orange
    final Color fallbackSurface = palette.surface.withValues(
      alpha: tokens.surfaceAlpha,
    );

    return BoxDecoration(
      borderRadius: tokens.radius,
      color: gradientColors.isEmpty
          ? (config.backgroundColor ?? fallbackSurface)
          : null,
      gradient: gradientColors.isEmpty
          ? null
          : LinearGradient(
              begin: AppConstants.gradientVerticalBegin,
              end: AppConstants.gradientVerticalEnd,
              colors: gradientColors,
              stops: gradientStops,
            ),
      border: border,
      boxShadow: shadows,
    );
  }
}
