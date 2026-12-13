import 'package:flutter/material.dart';
import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'glass_surface_style.dart';

/// ===========================================================================
/// GLASS SURFACE RESOLVED TOKENS
/// ===========================================================================
///
/// Tous les clamp() sont faits ici, une seule fois.
/// Le Renderer ne fait plus aucun clamp.
/// ===========================================================================

@immutable
class GlassSurfaceResolvedTokens {
  // Opacity
  final double surfaceAlpha;
  final double disabledAlpha;
  // Border
  final double borderWidth;
  final double borderOpacity;
  // Shadow
  final double shadowBlur;
  final double shadowOpacity;
  final double shadowOffsetY;
  final double effectiveShadowBlur;
  final double effectiveShadowOpacity;
  // Glow
  final double glowBlur;
  final double glowOpacity;
  // Backdrop
  final double bgBlur;
  final double bgNoise;
  final double depthMultiplier;
  final double roleTintMultiplier;
  final BorderRadius radius;
  final bool borderEnabled;

  const GlassSurfaceResolvedTokens({
    required this.surfaceAlpha,
    required this.disabledAlpha,
    required this.borderWidth,
    required this.borderOpacity,
    required this.shadowBlur,
    required this.shadowOpacity,
    required this.shadowOffsetY,
    required this.effectiveShadowBlur,
    required this.effectiveShadowOpacity,
    required this.glowBlur,
    required this.glowOpacity,
    required this.bgBlur,
    required this.bgNoise,
    required this.depthMultiplier,
    required this.roleTintMultiplier,
    required this.radius,
    required this.borderEnabled,
  });

  // ===========================================================================
  // FACTORY RESOLVE - C'est ça qui te manquait
  // ===========================================================================

  static GlassSurfaceResolvedTokens resolve({
    required GlassThemeState theme,
    required GlassSurfaceStyle surfaceStyle,
    required GlassEffects effects,
    required GlassSurfaceRole role,
    required double calculatedSurfaceAlpha,
  }) {
    // =========================================================================
    // APP BAR / FIELD MINIMUM
    // =========================================================================
    final double surfaceAlpha = switch (role) {
      GlassSurfaceRole.appBar =>
        calculatedSurfaceAlpha
            .clamp(AppConstants.appBarMinimumAlpha, AppConstants.fullOpacity)
            .toDouble(),
      GlassSurfaceRole.field =>
        calculatedSurfaceAlpha.clamp(0.82, AppConstants.fullOpacity).toDouble(),
      _ => calculatedSurfaceAlpha,
    };

    final double borderOpacity = effects.borderOpacity
        .clamp(AppConstants.minBorderOpacity, AppConstants.maxBorderOpacity)
        .toDouble();
    final double borderWidth = effects.borderWidth
        .clamp(AppConstants.minBorderWidth, AppConstants.maxBorderWidth)
        .toDouble();
    final double shadowBlur = effects.shadowBlur
        .clamp(AppConstants.minShadowBlur, AppConstants.maxShadowBlur)
        .toDouble();
    final double shadowOpacity = effects.shadowOpacity
        .clamp(AppConstants.minShadowOpacity, AppConstants.maxShadowOpacity)
        .toDouble();
    final double shadowOffsetY = effects.shadowOffsetY
        .clamp(AppConstants.minShadowOffsetY, AppConstants.maxShadowOffsetY)
        .toDouble();
    final double glowBlur = effects.glowBlur
        .clamp(AppConstants.minGlowBlur, AppConstants.maxGlowBlur)
        .toDouble();
    final double glowOpacity = effects.glowOpacity
        .clamp(AppConstants.minGlowOpacity, AppConstants.maxGlowOpacity)
        .toDouble();
    final double depth = surfaceStyle.getRoleDepthMultiplier(role);
    final double roleTint = _getRoleTint(role);

    final BorderRadius radius = BorderRadius.circular(
      theme.borderRadius
          .clamp(AppConstants.minBorderRadius, AppConstants.maxBorderRadius)
          .toDouble(),
    );

    final double bgBlur = surfaceStyle
        .getBgBlur(theme: theme, role: role)
        .clamp(AppConstants.minBlur, AppConstants.maxBlur)
        .toDouble();
    final double bgNoise = surfaceStyle
        .getBgNoise(theme: theme, role: role)
        .clamp(AppConstants.minNoise, AppConstants.maxNoise)
        .toDouble();

    return GlassSurfaceResolvedTokens(
      surfaceAlpha: surfaceAlpha,
      disabledAlpha: surfaceStyle.getDisabledAlpha(true),
      borderWidth: borderWidth,
      borderOpacity: borderOpacity,
      shadowBlur: shadowBlur,
      shadowOpacity: shadowOpacity,
      shadowOffsetY: shadowOffsetY,
      effectiveShadowBlur: (shadowBlur * depth)
          .clamp(AppConstants.minShadowBlur, AppConstants.maxShadowBlur)
          .toDouble(),
      effectiveShadowOpacity: (shadowOpacity * depth)
          .clamp(AppConstants.minShadowOpacity, AppConstants.maxShadowOpacity)
          .toDouble(),
      glowBlur: glowBlur,
      glowOpacity: glowOpacity,
      bgBlur:
          surfaceStyle.isOpaque || surfaceStyle.style == GlassStyle.classicSb
          ? AppConstants.minBlur
          : bgBlur,
      bgNoise: surfaceStyle.style == GlassStyle.classicSb
          ? AppConstants.minNoise
          : bgNoise,
      depthMultiplier: depth,
      roleTintMultiplier: roleTint,
      radius: radius,
      borderEnabled: theme.enableBorder && effects.enableBorder,
    );
  }

  static double _getRoleTint(GlassSurfaceRole role) {
    switch (role) {
      case GlassSurfaceRole.card:
        return AppConstants.roleTintCard;
      case GlassSurfaceRole.field:
        return AppConstants.roleTintField;
      case GlassSurfaceRole.panel:
        return AppConstants.roleTintPanel;
      case GlassSurfaceRole.header:
        return AppConstants.roleTintHeader;
      case GlassSurfaceRole.body:
        return AppConstants.roleTintBody;
      case GlassSurfaceRole.footer:
        return AppConstants.roleTintFooter;
      case GlassSurfaceRole.dialog:
        return AppConstants.roleTintDialog;
      case GlassSurfaceRole.modal:
        return AppConstants.roleTintModal;
      case GlassSurfaceRole.tooltip:
        return AppConstants.roleTintTooltip;
      case GlassSurfaceRole.menu:
        return AppConstants.roleTintMenu;
      case GlassSurfaceRole.appBar:
        return AppConstants.appBarTintMultiplier;
    }
  }

  GlassSurfaceResolvedTokens copyWith({
    BorderRadius? radius,
    double? surfaceAlpha,
  }) {
    return GlassSurfaceResolvedTokens(
      surfaceAlpha: surfaceAlpha ?? this.surfaceAlpha,
      disabledAlpha: disabledAlpha,
      borderWidth: borderWidth,
      borderOpacity: borderOpacity,
      shadowBlur: shadowBlur,
      shadowOpacity: shadowOpacity,
      shadowOffsetY: shadowOffsetY,
      effectiveShadowBlur: effectiveShadowBlur,
      effectiveShadowOpacity: effectiveShadowOpacity,
      glowBlur: glowBlur,
      glowOpacity: glowOpacity,
      bgBlur: bgBlur,
      bgNoise: bgNoise,
      depthMultiplier: depthMultiplier,
      roleTintMultiplier: roleTintMultiplier,
      radius: radius ?? this.radius,
      borderEnabled: borderEnabled,
    );
  }
}
