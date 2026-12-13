import 'package:flutter/material.dart';
import 'package:universal_glass/constants/app_constants.dart';
import '../glass_surface_config.dart';
import '../glass_surface_resolved_tokens.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ===========================================================================
/// GLASS TRANSPARENT RESOLVER
/// ===========================================================================
///
/// Résout la décoration pour les styles transparents teintés :
///
/// - transparentAqua
/// - transparentRed
/// - transparentGreen
/// - custom
///
/// Priorité du gradient :
/// 1. gradient personnalisé
/// 2. gradient chargé
/// 3. gradient du thème
/// 4. fallback glass
///
/// FIX NOTCH : field est forcé opaque 1.0 quand pas de gradient pour
/// que le label flottant masque la bordure.
/// ===========================================================================

class GlassTransparentResolver {
  const GlassTransparentResolver._();

  static BoxDecoration resolve({
    required GlassSurfaceResolvedTokens tokens,
    required GlassSurfaceConfig config,
    required List<Color> gradientColors,
    required List<double>? gradientStops,
    required Border? border,
    required List<BoxShadow> shadows,
    required Color tintColor,
  }) {
    // =======================================================================
    // ROLE TINT
    // =======================================================================

    final double roleTint = config.getRoleTintMultiplier();

    final double topAlpha = (tokens.surfaceAlpha * roleTint)
        .clamp(AppConstants.transparentOpacity, AppConstants.fullOpacity)
        .toDouble();

    final double bottomFactor = config.role == GlassSurfaceRole.appBar
        ? AppConstants.appBarGlassBottomFactor
        : AppConstants.transparentGlassBottomFactor;

    final double bottomAlpha = (tokens.surfaceAlpha * bottomFactor * roleTint)
        .clamp(AppConstants.transparentOpacity, AppConstants.fullOpacity)
        .toDouble();

    // =======================================================================
    // FALLBACK GRADIENT
    // =======================================================================

    final LinearGradient fallback = LinearGradient(
      begin: AppConstants.gradientBegin,
      end: AppConstants.gradientEnd,
      colors: <Color>[
        tintColor.withValues(alpha: topAlpha),
        tintColor.withValues(alpha: bottomAlpha),
      ],
    );

    // =======================================================================
    // GRADIENT FINAL
    // =======================================================================

    final bool hasGradient = gradientColors.isNotEmpty;

    final LinearGradient? gradient = config.theme.enableGradient
        ? hasGradient
              ? LinearGradient(
                  begin: AppConstants.gradientBegin,
                  end: AppConstants.gradientEnd,
                  colors: gradientColors,
                  stops: gradientStops,
                )
              : fallback
        : null;

    // =======================================================================
    // COLOR FINALE - FIX NOTCH
    // =======================================================================
    //
    // Si pas de gradient et role field, on force 1.0 opaque.
    // Sinon on garde surfaceAlpha.
    // =======================================================================

    final Color? color = config.theme.enableGradient
        ? null
        : config.role == GlassSurfaceRole.field
        ? tintColor.withValues(alpha: 1.0)
        : tintColor.withValues(alpha: tokens.surfaceAlpha);

    return BoxDecoration(
      borderRadius: tokens.radius,
      color: color,
      gradient: gradient,
      border: border,
      boxShadow: shadows,
    );
  }
}
