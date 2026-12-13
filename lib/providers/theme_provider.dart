// ============================================================================
// GLASS — THEME PROVIDER
// ============================================================================
//
// Gestion globale du thème de l'application.
//
// Ce fichier est la source unique de vérité pour :
//
// - AppThemeMode (system/light/dark)
// - GlassVisualStyle (aqua/classic) - SEPARE
// - ThemeState
// - ThemeNotifier
// - themeProvider
// - materialThemeModeProvider
// - glassThemeProvider
//
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'shared_preferences_provider.dart';

// ============================================================================
// ENUMS SÉPARÉS - FIX BUG
// ============================================================================

// ============================================================================
// ÉTAT DU THÈME
// ============================================================================

class ThemeState {
  final AppThemeMode mode;
  final GlassVisualStyle visualStyle;

  final bool enableGradient;
  final bool enableBlur;
  final bool enableNoise;

  const ThemeState(
    this.mode, {
    this.visualStyle = GlassVisualStyle.aqua,
    this.enableGradient = true,
    this.enableBlur = true,
    this.enableNoise = true,
  });

  // ==========================================================================
  // COPY WITH
  // ==========================================================================

  ThemeState copyWith({
    AppThemeMode? mode,
    GlassVisualStyle? visualStyle,
    bool? enableGradient,
    bool? enableBlur,
    bool? enableNoise,
  }) {
    return ThemeState(
      mode ?? this.mode,
      visualStyle: visualStyle ?? this.visualStyle,
      enableGradient: enableGradient ?? this.enableGradient,
      enableBlur: enableBlur ?? this.enableBlur,
      enableNoise: enableNoise ?? this.enableNoise,
    );
  }

  // ==========================================================================
  // CONVERSION VERS THEMEMODE
  // ==========================================================================

  ThemeMode get materialThemeMode {
    switch (mode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.light:
        return ThemeMode.light;
    }
  }

  // ==========================================================================
  // HELPERS GLASS - SÉPARÉS
  // ==========================================================================

  bool get isAqua => visualStyle == GlassVisualStyle.aqua;
  bool get isClassic => visualStyle == GlassVisualStyle.classic;

  bool get isDarkMode => mode == AppThemeMode.dark;
  bool get isLightMode => mode == AppThemeMode.light;
  bool get isSystem => mode == AppThemeMode.system;

  // ==========================================================================
  // DEBUG
  // ==========================================================================

  @override
  String toString() {
    return 'ThemeState(mode: $mode, visual: $visualStyle, gradient: $enableGradient, blur: $enableBlur, noise: $enableNoise)';
  }
}

// ============================================================================
// NOTIFIER DU THÈME
// ============================================================================

class ThemeNotifier extends Notifier<ThemeState> {
  // ==========================================================================
  // CLÉS DE PERSISTANCE - SÉPARÉES
  // ==========================================================================

  static const String themeKey = 'app_theme_mode';
  static const String visualStyleKey = 'app_visual_style';
  static const String enableGradientKey = 'app_enable_gradient';
  static const String enableBlurKey = 'app_enable_blur';
  static const String enableNoiseKey = 'app_enable_noise';

  // ==========================================================================
  // BUILD - AVEC MIGRATION LEGACY
  // ==========================================================================

  @override
  ThemeState build() {
    final prefs = ref.read(sharedPreferencesProvider);

    final int savedIndex = prefs.getInt(themeKey) ?? AppThemeMode.system.index;
    final int savedVisualIndex =
        prefs.getInt(visualStyleKey) ?? GlassVisualStyle.aqua.index;

    final bool savedGradient = prefs.getBool(enableGradientKey) ?? true;
    final bool savedBlur = prefs.getBool(enableBlurKey) ?? true;
    final bool savedNoise = prefs.getBool(enableNoiseKey) ?? true;

    // Migration legacy: si ancien index 3=aqua 4=classic
    AppThemeMode mode;
    GlassVisualStyle visual = GlassVisualStyle.aqua;

    if (savedIndex >= 3) {
      // Ancien enum avec aqua/classic
      mode = AppThemeMode.system;
      visual = savedIndex == 3
          ? GlassVisualStyle.aqua
          : GlassVisualStyle.classic;
    } else if (savedIndex < 0 || savedIndex >= AppThemeMode.values.length) {
      mode = AppThemeMode.system;
    } else {
      mode = AppThemeMode.values[savedIndex];
    }

    if (savedVisualIndex >= 0 &&
        savedVisualIndex < GlassVisualStyle.values.length) {
      visual = GlassVisualStyle.values[savedVisualIndex];
    }

    return ThemeState(
      mode,
      visualStyle: visual,
      enableGradient: savedGradient,
      enableBlur: savedBlur,
      enableNoise: savedNoise,
    );
  }

  // ==========================================================================
  // CHANGER LE THÈME - SÉPARÉ
  // ==========================================================================

  Future<void> setTheme(AppThemeMode mode) async {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(themeKey, mode.index);
  }

  Future<void> setVisualStyle(GlassVisualStyle style) async {
    if (state.visualStyle == style) return;
    state = state.copyWith(visualStyle: style);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(visualStyleKey, style.index);
  }

  // ==========================================================================
  // TOGGLES GLASS
  // ==========================================================================

  Future<void> setEnableGradient(bool value) async {
    state = state.copyWith(enableGradient: value);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(enableGradientKey, value);
  }

  Future<void> setEnableBlur(bool value) async {
    state = state.copyWith(enableBlur: value);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(enableBlurKey, value);
  }

  Future<void> setEnableNoise(bool value) async {
    state = state.copyWith(enableNoise: value);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(enableNoiseKey, value);
  }

  // ==========================================================================
  // PRESETS RAPIDES - SÉPARÉS
  // ==========================================================================

  Future<void> setSystemTheme() async => await setTheme(AppThemeMode.system);
  Future<void> setDarkTheme() async => await setTheme(AppThemeMode.dark);
  Future<void> setLightTheme() async => await setTheme(AppThemeMode.light);
  Future<void> setAquaTheme() async =>
      await setVisualStyle(GlassVisualStyle.aqua);
  Future<void> setClassicTheme() async =>
      await setVisualStyle(GlassVisualStyle.classic);

  // ==========================================================================
  // BASCULER ENTRE SOMBRE ET CLAIR - SÉPARÉ
  // ==========================================================================

  Future<void> toggleDarkLight() async {
    if (state.isDarkMode) {
      await setTheme(AppThemeMode.light);
    } else {
      await setTheme(AppThemeMode.dark);
    }
  }

  Future<void> toggleAquaClassic() async {
    await setVisualStyle(
      state.isAqua ? GlassVisualStyle.classic : GlassVisualStyle.aqua,
    );
  }

  // ==========================================================================
  // RÉINITIALISATION
  // ==========================================================================

  Future<void> reset() async {
    await setSystemTheme();
    await setVisualStyle(GlassVisualStyle.aqua);
    await setEnableGradient(true);
    await setEnableBlur(true);
    await setEnableNoise(true);
  }
}

// ============================================================================
// PROVIDER GLOBAL DU THÈME
// ============================================================================

final themeProvider = NotifierProvider<ThemeNotifier, ThemeState>(
  ThemeNotifier.new,
);

// ============================================================================
// PROVIDER MATERIAL THEME MODE
// ============================================================================

final materialThemeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeProvider.select((state) => state.materialThemeMode));
});

// ============================================================================
// PROVIDER GLASS HELPERS
// ============================================================================

final isAquaModeProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider.select((state) => state.isAqua));
});

final isClassicModeProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider.select((state) => state.isClassic));
});

// ============================================================================
// FIN
// ============================================================================
