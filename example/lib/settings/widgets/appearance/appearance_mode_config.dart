import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

@immutable
class AppearanceModeConfig {
  final AppThemeMode mode;
  final GlassVisualStyle visual;
  final String label;
  final IconData icon;
  final GlassStyle glassStyle;
  final List<Color> defaultBackground;
  final bool supportsGradient;
  final bool supportsBlur;
  final bool supportsNoise;
  final double defaultBlur;
  final double defaultNoise;
  final double defaultOpacity;
  final double defaultBorderOpacity;
  final double defaultGlowOpacity;
  final bool enableHover;

  const AppearanceModeConfig({
    required this.mode,
    required this.visual,
    required this.label,
    required this.icon,
    required this.glassStyle,
    required this.defaultBackground,
    required this.supportsGradient,
    required this.supportsBlur,
    required this.supportsNoise,
    required this.defaultBlur,
    required this.defaultNoise,
    required this.defaultOpacity,
    required this.defaultBorderOpacity,
    required this.defaultGlowOpacity,
    required this.enableHover,
  });

  bool get isAqua => visual == GlassVisualStyle.aqua;
  bool get isClassic => visual == GlassVisualStyle.classic;
  bool get isDark => mode == AppThemeMode.dark;
  bool get canEditGradient => supportsGradient;
  bool get canEditBlur => supportsBlur;
  bool get canEditNoise => supportsNoise;

  static AppearanceModeConfig fromMode(
    AppThemeMode mode, {
    GlassVisualStyle visual = GlassVisualStyle.aqua,
  }) {
    if (mode == AppThemeMode.system) {
      return AppearanceModeConfig(
        mode: mode,
        visual: visual,
        label: 'Système',
        icon: Icons.brightness_auto,
        glassStyle: GlassStyle.transparentAqua,
        defaultBackground: const [Color(0xFF121212), Color(0xFF1A1A1A)],
        supportsGradient: true,
        supportsBlur: true,
        supportsNoise: true,
        defaultBlur: 12,
        defaultNoise: 0.03,
        defaultOpacity: 0.08,
        defaultBorderOpacity: 0.18,
        defaultGlowOpacity: 0.14,
        enableHover: true,
      );
    }
    if (mode == AppThemeMode.light) {
      return AppearanceModeConfig(
        mode: mode,
        visual: GlassVisualStyle.aqua,
        label: 'Clair Aqua',
        icon: Icons.light_mode,
        glassStyle: GlassStyle.transparentAqua,
        defaultBackground: const [Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
        supportsGradient: true,
        supportsBlur: true,
        supportsNoise: true,
        defaultBlur: 12,
        defaultNoise: 0.02,
        defaultOpacity: 0.15,
        defaultBorderOpacity: 0.18,
        defaultGlowOpacity: 0.10,
        enableHover: true,
      );
    }
    // dark
    return AppearanceModeConfig(
      mode: AppThemeMode.dark,
      visual: visual,
      label: visual == GlassVisualStyle.classic
          ? 'Sombre Classic'
          : 'Sombre Aqua',
      icon: Icons.dark_mode,
      glassStyle: visual == GlassVisualStyle.classic
          ? GlassStyle.opaqueMat
          : GlassStyle.transparentAqua,
      defaultBackground: const [Color(0xFF121212), Color(0xFF1A1A1A)],
      supportsGradient: true,
      supportsBlur: true,
      supportsNoise: true,
      defaultBlur: 12,
      defaultNoise: 0.03,
      defaultOpacity: 0.95,
      defaultBorderOpacity: 0.28,
      defaultGlowOpacity: 0.22,
      enableHover: true,
    );
  }

  static AppearanceModeConfig fromVisual(GlassVisualStyle visual) {
    if (visual == GlassVisualStyle.aqua) {
      return const AppearanceModeConfig(
        mode: AppThemeMode.light,
        visual: GlassVisualStyle.aqua,
        label: 'Aqua',
        icon: Icons.water_drop,
        glassStyle: GlassStyle.customGradient,
        defaultBackground: [Color(0xFF4DD0E1), Color(0xFF00BCD4)],
        supportsGradient: true,
        supportsBlur: true,
        supportsNoise: true,
        defaultBlur: 12,
        defaultNoise: 0.04,
        defaultOpacity: 0.08,
        defaultBorderOpacity: 0.18,
        defaultGlowOpacity: 0.14,
        enableHover: true,
      );
    }
    return const AppearanceModeConfig(
      mode: AppThemeMode.dark,
      visual: GlassVisualStyle.classic,
      label: 'Classic',
      icon: Icons.dark_mode,
      glassStyle: GlassStyle.opaqueMat,
      defaultBackground: [Color(0xFF121212), Color(0xFF1A1A1A)],
      supportsGradient: true,
      supportsBlur: true,
      supportsNoise: true,
      defaultBlur: 12,
      defaultNoise: 0.03,
      defaultOpacity: 0.95,
      defaultBorderOpacity: 0.28,
      defaultGlowOpacity: 0.22,
      enableHover: true,
    );
  }

  static List<AppearanceModeConfig> get selectableModes => [
    fromVisual(GlassVisualStyle.aqua),
    fromVisual(GlassVisualStyle.classic),
  ];
  static List<AppearanceModeConfig> get allModes => [
    fromMode(AppThemeMode.system),
    fromMode(AppThemeMode.light),
    fromMode(AppThemeMode.dark, visual: GlassVisualStyle.aqua),
    fromMode(AppThemeMode.dark, visual: GlassVisualStyle.classic),
  ];
  static List<AppearanceModeConfig> get all => allModes;
}
