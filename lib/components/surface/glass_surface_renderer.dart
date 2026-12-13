import 'package:flutter/material.dart';

import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/components/surface/glass_surface_gradient.dart';
import 'package:universal_glass/components/surface/glass_surface_gradient_resolver.dart';

import 'glass_content_style.dart';
import 'glass_surface_config.dart';
import 'glass_surface_layers.dart';
import 'glass_surface_style.dart';
import 'glass_surface_resolved_tokens.dart';
import 'glass_surface_decoration_resolver.dart';

class GlassSurfaceRenderer extends StatelessWidget {
  final Widget child;
  final GlassInputDecoration decoration;
  final GlassSurfaceConfig config;

  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Clip clipBehavior;
  final String? errorText;
  final VoidCallback? onTap;
  final ValueChanged<bool> onHoverChanged;

  const GlassSurfaceRenderer({
    super.key,
    required this.child,
    required this.decoration,
    required this.config,
    required this.onHoverChanged,
    this.onTap,
    this.width,
    this.height,
    this.constraints,
    this.padding,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.errorText,
  });

  // ===========================================================================
  // TINT COLOR
  // ===========================================================================

  Color _getTintColor(
    GlassStyle style,
    GlassColorPalette palette,
    bool useAqua,
  ) {
    switch (style) {
      case GlassStyle.transparentRed:
        return AppConstants.transparentRed;
      case GlassStyle.transparentGreen:
        return AppConstants.transparentGreen;
      case GlassStyle.transparentAqua:
        return useAqua ? AppConstants.aquaAccent : AppConstants.classicAccent;
      default:
        // FOND = JAMAIS orange/aqua, toujours surface sombre
        return palette.surface;
    }
  }

  // ===========================================================================
  // ROLE TINT
  // ===========================================================================

  double _getRoleTintMultiplier(GlassSurfaceRole role) {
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

  // ===========================================================================
  // BORDER
  // ===========================================================================

  Border? _buildBorder({
    required bool enabled,
    required double width,
    required Color color,
  }) {
    if (!enabled || width <= AppConstants.minBorderWidth) return null;
    return Border.all(color: color, width: width);
  }

  // ===========================================================================
  // BUILD - PERF : tous les clamp() sont dans config.resolvedTokens
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassSurfaceConfig cfg = config;
    final GlassThemeState theme = cfg.theme;
    final GlassSurfaceStyle surfaceStyle = GlassSurfaceStyle(cfg.style);
    final GlassEffects effects = cfg.effects ?? GlassEffects.defaults();

    // =========================================================================
    // STYLE + ROLE
    // =========================================================================

    final GlassStyle style = cfg.style;
    final GlassSurfaceRole role = cfg.role;
    final bool isClassicSb = style == GlassStyle.classicSb;

    // =========================================================================
    // PALETTE
    // =========================================================================

    // =========================================================================
    // PALETTE - SÉPARÉ
    // =========================================================================

    final bool useAquaStyle =
        theme.useAquaStyle; // getter dérivé de visualStyle
    final GlassColorPalette palette =
        theme.palette; // déjà séparé dans GlassThemeState
    final Color primary = palette.primaryForMode(theme.themeMode);
    final Color light = palette.lightForMode(theme.themeMode);
    final Color accent = useAquaStyle
        ? AppConstants.aquaAccent
        : AppConstants.classicAccent;

    // =========================================================================
    // TINT
    // =========================================================================

    final Color styleTintColor = _getTintColor(style, palette, useAquaStyle);
    final Color tintColor =
        effects.tintColor ??
        (surfaceStyle.isTransparentTinted
            ? styleTintColor
            : cfg.backgroundColor ?? styleTintColor);

    // =========================================================================
    // TOKENS - CALCULÉ UNE FOIS DANS CONFIG
    // =========================================================================

    final double styleAlpha = surfaceStyle.baseAlpha;
    final double disabledAlpha = surfaceStyle.getDisabledAlpha(cfg.enabled);
    final double liveSurfaceOpacity = effects.surfaceOpacity
        .clamp(AppConstants.transparentOpacity, AppConstants.fullOpacity)
        .toDouble();
    final double roleAlpha = surfaceStyle.getRoleAlphaMultiplier(role);
    final double calculatedSurfaceAlpha =
        (styleAlpha * roleAlpha * liveSurfaceOpacity * disabledAlpha)
            .clamp(AppConstants.transparentOpacity, AppConstants.fullOpacity)
            .toDouble();

    // =========================================================================
    // APP BAR MINIMUM OPACITY + FIX NOTCH FIELD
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

    // =========================================================================
    // GRADIENT RESOLUTION
    // =========================================================================

    final GlassGradientResolution gradientRes = theme.enableGradient
        ? GlassSurfaceGradientResolver.resolve(
            style: style,
            isClassicSb: isClassicSb,
            useAquaStyle: useAquaStyle,
            accent: accent,
            baseAlpha: surfaceAlpha,
            disabledAlpha: disabledAlpha,
            palette: palette,
            theme: theme,
            customGradient: cfg.customGradient,
            loadedGradient: cfg.loadedGradient,
            originalResolver: () => GlassSurfaceGradient.resolve(
              style: style,
              useAquaStyle: useAquaStyle,
              baseAlpha: surfaceAlpha,
              palette: palette,
              theme: theme,
              customGradient: cfg.customGradient,
              loadedGradient: cfg.loadedGradient,
            ),
          )
        : const GlassGradientResolution(colors: <Color>[], stops: null);

    final List<Color> resolvedGradientColors = gradientRes.colors.map((
      Color c,
    ) {
      final double finalAlpha = role == GlassSurfaceRole.appBar
          ? c.a
                .clamp(
                  AppConstants.appBarMinimumAlpha,
                  AppConstants.fullOpacity,
                )
                .toDouble()
          : c.a
                .clamp(
                  AppConstants.transparentOpacity,
                  AppConstants.fullOpacity,
                )
                .toDouble();
      return c.withValues(alpha: finalAlpha);
    }).toList();

    // =========================================================================
    // TOKENS COMPLETS - Plus aucun clamp après ici
    // =========================================================================

    final double borderOpacity = effects.borderOpacity
        .clamp(AppConstants.minBorderOpacity, AppConstants.maxBorderOpacity)
        .toDouble();
    final double borderWidthRaw = effects.borderWidth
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

    final BorderRadius radius =
        borderRadius ??
        BorderRadius.circular(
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

    final GlassSurfaceResolvedTokens tokens = GlassSurfaceResolvedTokens(
      surfaceAlpha: surfaceAlpha,
      disabledAlpha: disabledAlpha,
      borderWidth: borderWidthRaw,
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
      bgBlur: surfaceStyle.isOpaque || isClassicSb
          ? AppConstants.minBlur
          : bgBlur,
      bgNoise: isClassicSb ? AppConstants.minNoise : bgNoise,
      depthMultiplier: depth,
      roleTintMultiplier: _getRoleTintMultiplier(role),
      radius: radius,
      borderEnabled: theme.enableBorder && effects.enableBorder,
    );

    // =========================================================================
    // BORDER
    // =========================================================================

    final Color defaultBorderBaseColor = isClassicSb
        ? accent
        : surfaceStyle.isTransparentTinted
        ? tintColor
        : cfg.hasError
        ? palette.error
        : cfg.isHovered
        ? light
        : primary;
    final Color defaultBorderColor = defaultBorderBaseColor.withValues(
      alpha: tokens.borderOpacity,
    );
    Color resolveBorder(Color c) => c.withValues(alpha: tokens.borderOpacity);

    final Color borderColor = cfg.hasError
        ? palette.error.withValues(alpha: tokens.borderOpacity)
        : cfg.isFocused
        ? cfg.focusBorderColor != null
              ? resolveBorder(cfg.focusBorderColor!)
              : light.withValues(alpha: tokens.borderOpacity)
        : cfg.borderColor != null
        ? resolveBorder(cfg.borderColor!)
        : defaultBorderColor;

    final double borderWidth = !tokens.borderEnabled
        ? AppConstants.minBorderWidth
        : cfg.hasError
        ? (cfg.errorBorderWidth ?? tokens.borderWidth)
              .clamp(AppConstants.minBorderWidth, AppConstants.maxBorderWidth)
              .toDouble()
        : cfg.isFocused
        ? (cfg.focusBorderWidth ?? tokens.borderWidth)
              .clamp(AppConstants.minBorderWidth, AppConstants.maxBorderWidth)
              .toDouble()
        : tokens.borderWidth;

    final Border? resolvedBorder = _buildBorder(
      enabled: tokens.borderEnabled,
      width: borderWidth,
      color: borderColor,
    );

    // =========================================================================
    // SHADOWS / GLOW
    // =========================================================================

    final Color glowColor = surfaceStyle.isTransparentTinted
        ? tintColor
        : primary;

    final List<BoxShadow> cardGlow = <BoxShadow>[
      if (effects.enableGlow &&
          tokens.glowOpacity > AppConstants.minGlowOpacity &&
          tokens.glowBlur > AppConstants.minGlowBlur)
        BoxShadow(
          color: glowColor.withValues(alpha: tokens.glowOpacity),
          blurRadius: tokens.glowBlur,
          spreadRadius: AppConstants.transparentOpacity,
          offset: Offset.zero,
        ),
      if (effects.enableShadow &&
          tokens.effectiveShadowOpacity > AppConstants.minShadowOpacity &&
          tokens.effectiveShadowBlur > AppConstants.minShadowBlur)
        BoxShadow(
          color: palette.black.withValues(alpha: tokens.effectiveShadowOpacity),
          blurRadius: tokens.effectiveShadowBlur,
          spreadRadius: AppConstants.transparentOpacity,
          offset: Offset(
            AppConstants.transparentOpacity,
            tokens.shadowOffsetY * tokens.depthMultiplier,
          ),
        ),
    ];

    // =========================================================================
    // FINAL DECORATION - DÉLÉGUÉ AUX 3 RESOLVERS
    // =========================================================================

    final BoxDecoration finalDecoration =
        GlassSurfaceDecorationResolver.resolve(
          config: cfg,
          tokens: tokens,
          gradientColors: resolvedGradientColors,
          gradientStops: gradientRes.stops,
          border: resolvedBorder,
          shadows: cardGlow,
          tintColor: tintColor,
          primary: primary,
        );

    // =========================================================================
    // CONTENT + SURFACE + LAYERS
    // =========================================================================

    final Color contentColor = isClassicSb
        ? AppConstants.white
        : surfaceStyle.forceLightText
        ? AppConstants.white.withValues(alpha: disabledAlpha)
        : cfg.enabled
        ? palette.textPrimary
        : palette.textPrimary.withValues(
            alpha: AppConstants.disabledContentOpacity,
          );

    final EdgeInsetsGeometry responsivePadding = surfaceStyle
        .getResponsivePadding(
          context: context,
          padding: padding,
          horizontalPadding: decoration.safeHorizontalPadding,
          verticalPadding: decoration.safeVerticalPadding,
        );

    final Widget baseContent = GlassContentStyle(
      decoration: decoration,
      contentColor: contentColor,
      child: child,
    );

    final Widget baseSurface = Container(
      width: width,
      height: height,
      constraints: constraints,
      decoration: finalDecoration,
      child: Padding(padding: responsivePadding, child: baseContent),
    );

    final Widget glassLayer = GlassSurfaceLayers(
      surface: baseSurface,
      radius: radius,
      blur: tokens.bgBlur,
      noise: tokens.bgNoise,
      clipBehavior: clipBehavior,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: cfg.enabled ? onTap : null,
        onHover: onHoverChanged,
        borderRadius: radius,
        excludeFromSemantics: false,
        child: glassLayer,
      ),
    );
  }
}
