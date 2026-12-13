import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_operation_result.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_codec.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_service.dart';
import 'appearance_profiles.dart';
import 'appearance_settings.dart';

class AppearanceController {
  final Ref ref;
  final SharedPreferences preferences;
  AppearanceController(this.ref, this.preferences);

  String get _profilesKey => AppConstants.appearanceSettingsKey;
  String get _activeModeKey => 'appearance_active_mode';
  String get _activeVisualKey => 'appearance_active_visual';

  AppThemeMode get _safeMode {
    final m = _getActiveThemeModeRaw();
    return m == AppThemeMode.system ? AppThemeMode.dark : m;
  }

  AppThemeMode _getActiveThemeModeRaw() {
    final value = preferences.getString(_activeModeKey);
    if (value == null || value.isEmpty) {
      return AppThemeMode.dark;
    }
    return _parseThemeMode(value);
  }

  AppThemeMode get activeMode => _safeMode;
  GlassVisualStyle get activeVisual => _getActiveVisual();
  AppThemeMode getActiveThemeMode() => _safeMode;
  GlassVisualStyle getActiveVisual() => _getActiveVisual();

  AppearanceProfiles defaultProfiles() {
    const defaults = AppearanceSettings();
    return AppearanceProfiles(
      aqua: defaults.copyWith(themeMode: 'light', visualStyle: 'aqua'),
      classic: defaults.copyWith(themeMode: 'dark', visualStyle: 'classic'),
      light: defaults.copyWith(themeMode: 'light', visualStyle: 'aqua'),
      dark: defaults.copyWith(themeMode: 'dark', visualStyle: 'classic'),
    );
  }

  AppearanceProfiles loadProfiles() {
    final storedJson = preferences.getString(_profilesKey);
    if (storedJson != null && storedJson.isNotEmpty) {
      if (storedJson.contains('429494') ||
          storedJson.toUpperCase().contains('FF9800') ||
          storedJson.toUpperCase().contains('FFAB40')) {
        preferences.remove(_profilesKey);
      } else {
        try {
          final decoded = jsonDecode(storedJson);
          if (decoded is Map) {
            final map = Map<String, dynamic>.from(decoded);
            if (_isProfilesJson(map)) {
              return AppearanceProfiles.fromJson(
                map,
                fallback: defaultProfiles(),
              );
            }
            final legacy = AppearanceSettings.fromJson(map);
            final migrated = _migrateSingleSettings(legacy);
            _saveMigratedModes(legacy.themeMode, legacy.visualStyle);
            return migrated;
          }
        } catch (_) {}
      }
    }
    final legacy = _loadLegacySettings();
    final migrated = _migrateSingleSettings(legacy);
    _saveMigratedModes(legacy.themeMode, legacy.visualStyle);
    return migrated;
  }

  AppearanceSettings loadForMode(AppThemeMode mode) {
    return loadProfiles().forMode(
      mode == AppThemeMode.system ? AppThemeMode.dark : mode,
    );
  }

  AppearanceSettings loadForCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
  ) {
    return loadProfiles().forCombined(
      mode == AppThemeMode.system ? AppThemeMode.dark : mode,
      visual,
    );
  }

  AppearanceSettings load() {
    final profiles = loadProfiles();
    return profiles.forCombined(_safeMode, _getActiveVisual());
  }

  Future<AppearanceSettings> apply(AppearanceSettings settings) async {
    final notifier = ref.read(glassThemeProvider.notifier);
    final themeMode = _parseThemeMode(settings.themeMode);
    final visual = _parseVisual(settings.visualStyle);
    final safeTheme = themeMode == AppThemeMode.system
        ? AppThemeMode.dark
        : themeMode;
    notifier.setThemeMode(safeTheme);
    notifier.setVisualStyle(visual);
    final glassStyle = _parseGlassStyle(settings.glassStyle);
    await notifier.setGlassStyle(glassStyle);
    await notifier.setAquaStyle(visual == GlassVisualStyle.aqua);
    await notifier.setEnableGradient(settings.enableGradient);
    final aquaColors = _toColors(_filterOrange(settings.aquaColors));
    final classicColors = _toColors(_filterOrange(settings.classicColors));
    if (aquaColors.isNotEmpty) {
      await notifier.setAquaGradient(aquaColors);
    }
    if (classicColors.isNotEmpty) {
      await notifier.setClassicGradient(classicColors);
    }
    final gradientDensity = settings.gradientDensity
        .round()
        .clamp(2, 4)
        .toDouble();
    await notifier.setGradientDensity(gradientDensity);
    await notifier.setGradientOpacity(settings.effectiveGradientOpacity);
    await notifier.setEnableBlur(settings.enableBlur);
    await notifier.setBlur(settings.effectiveBlur);
    await notifier.setEnableNoise(settings.enableNoise);
    await notifier.setNoise(settings.effectiveNoise);
    await _saveActiveSettings(settings);
    return settings;
  }

  Future<AppearanceSettings> applyProfile(AppThemeMode mode) async {
    final safe = mode == AppThemeMode.system ? AppThemeMode.dark : mode;
    return apply(loadProfiles().forMode(safe));
  }

  Future<AppearanceSettings> applyCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
  ) async {
    final safe = mode == AppThemeMode.system ? AppThemeMode.dark : mode;
    return apply(loadProfiles().forCombined(safe, visual));
  }

  Future<AppearanceSettings> applyAndReturn(AppearanceSettings settings) {
    return apply(settings);
  }

  // --- AVEC apply global (pour _visuals, glassStyle, etc) ---
  Future<AppearanceSettings> updateProfile(
    AppThemeMode mode,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final safeMode = mode == AppThemeMode.system ? _safeMode : mode;
    final profiles = loadProfiles();
    final current = profiles.forMode(safeMode);
    final updated = updater(current);
    final updatedProfiles = profiles.updateMode(
      safeMode,
      updated.copyWith(
        themeMode: safeMode.name,
        classicColors: _filterOrange(updated.classicColors),
        aquaColors: _filterOrange(updated.aquaColors),
      ),
    );
    await _saveProfiles(updatedProfiles);
    if (_safeMode == safeMode) {
      await _applyWithoutSaving(updated.copyWith(themeMode: safeMode.name));
    }
    return updated.copyWith(themeMode: safeMode.name);
  }

  Future<AppearanceSettings> updateProfileCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final safeMode = mode == AppThemeMode.system ? _safeMode : mode;
    final profiles = loadProfiles();
    final current = profiles.forCombined(safeMode, visual);
    final updated = updater(current);
    final cleaned = updated.copyWith(
      themeMode: safeMode.name,
      visualStyle: visual.name,
      classicColors: _filterOrange(updated.classicColors),
      aquaColors: _filterOrange(updated.aquaColors),
    );
    final updatedProfiles = profiles.updateCombined(safeMode, visual, cleaned);
    await _saveProfiles(updatedProfiles);
    if (_safeMode == safeMode && _getActiveVisual() == visual) {
      await _applyWithoutSaving(cleaned);
    }
    return cleaned;
  }

  // --- SANS apply global (pour Input, Form, Toast, etc) ---
  Future<AppearanceSettings> updateProfileSilently(
    AppThemeMode mode,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final safeMode = mode == AppThemeMode.system ? _safeMode : mode;
    final profiles = loadProfiles();
    final current = profiles.forMode(safeMode);
    final updated = updater(current);
    final updatedProfiles = profiles.updateMode(
      safeMode,
      updated.copyWith(
        themeMode: safeMode.name,
        classicColors: _filterOrange(updated.classicColors),
        aquaColors: _filterOrange(updated.aquaColors),
      ),
    );
    await _saveProfiles(updatedProfiles);
    return updated.copyWith(themeMode: safeMode.name);
  }

  Future<AppearanceSettings> updateProfileCombinedSilently(
    AppThemeMode mode,
    GlassVisualStyle visual,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final safeMode = mode == AppThemeMode.system ? _safeMode : mode;
    final profiles = loadProfiles();
    final current = profiles.forCombined(safeMode, visual);
    final updated = updater(current);
    final cleaned = updated.copyWith(
      themeMode: safeMode.name,
      visualStyle: visual.name,
      classicColors: _filterOrange(updated.classicColors),
      aquaColors: _filterOrange(updated.aquaColors),
    );
    final updatedProfiles = profiles.updateCombined(safeMode, visual, cleaned);
    await _saveProfiles(updatedProfiles);
    return cleaned;
  }

  Future<AppearanceSettings> update(
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    return updateProfileCombined(_safeMode, _getActiveVisual(), updater);
  }

  Future<AppearanceSettings> updateSilently(
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    return updateProfileCombinedSilently(
      _safeMode,
      _getActiveVisual(),
      updater,
    );
  }

  Future<AppearanceSettings> changeThemeMode(AppThemeMode mode) async {
    final safe = mode == AppThemeMode.system ? AppThemeMode.dark : mode;
    await preferences.setString(_activeModeKey, safe.name);
    final profiles = loadProfiles();
    final selected = profiles.forCombined(safe, _getActiveVisual());
    await _applyWithoutSaving(selected);
    return selected;
  }

  Future<AppearanceSettings> changeVisualStyle(GlassVisualStyle style) async {
    await preferences.setString(_activeVisualKey, style.name);
    final profiles = loadProfiles();
    final selected = profiles.forCombined(_safeMode, style);
    await _applyWithoutSaving(selected);
    return selected;
  }

  Future<AppearanceSettings> changeGlassStyle(String glassStyle) {
    return update((s) => s.copyWith(glassStyle: glassStyle));
  }

  Future<AppearanceSettings> changeGlassStyleForMode(
    AppThemeMode mode,
    String glassStyle,
  ) {
    return updateProfile(mode, (s) => s.copyWith(glassStyle: glassStyle));
  }

  Future<AppearanceSettings> setAquaColors(List<int> colors) {
    return update((s) => s.copyWith(aquaColors: _filterOrange(colors)));
  }

  Future<AppearanceSettings> setClassicColors(List<int> colors) {
    return update((s) => s.copyWith(classicColors: _filterOrange(colors)));
  }

  Future<AppearanceProfiles> resetProfiles() async {
    await preferences.remove(_profilesKey);
    await preferences.remove(_activeModeKey);
    await preferences.remove(_activeVisualKey);
    await _removeLegacyKeys();
    final profiles = defaultProfiles();
    await _saveProfiles(profiles);
    await preferences.setString(_activeModeKey, AppThemeMode.dark.name);
    await preferences.setString(
      _activeVisualKey,
      GlassVisualStyle.classic.name,
    );
    await _applyWithoutSaving(
      profiles.forCombined(AppThemeMode.dark, GlassVisualStyle.classic),
    );
    return profiles;
  }

  Future<AppearanceSettings> reset() async {
    final profiles = await resetProfiles();
    return profiles.forCombined(_safeMode, _getActiveVisual());
  }

  Future<void> _saveProfiles(AppearanceProfiles profiles) async {
    await preferences.setString(_profilesKey, profiles.encode());
  }

Future<AppearanceOperationResult<AppearanceProfilesDocument>>
    importProfiles() async {
  final AppearanceProfiles currentProfiles = loadProfiles();

  final AppThemeMode currentMode = _safeMode;

  final GlassVisualStyle currentVisual = _getActiveVisual();

  final AppearanceOperationResult<String> fileResult =
      await AppearanceProfilesService.importJson();

  // ==========================================================================
  // ANNULATION
  // ==========================================================================

  if (fileResult.isCancelled) {
    return AppearanceOperationResult<AppearanceProfilesDocument>.cancelled(
      message: fileResult.message ?? 'Importation annulée.',
    );
  }

  // ==========================================================================
  // ERREUR DE LECTURE
  // ==========================================================================

  if (fileResult.isError) {
    return AppearanceOperationResult<AppearanceProfilesDocument>.error(
      message: fileResult.message ?? 'Impossible d’importer le fichier.',
      error: fileResult.error,
      stackTrace: fileResult.stackTrace,
    );
  }

  // ==========================================================================
  // JSON
  // ==========================================================================

  final String? jsonString = fileResult.data;

  if (jsonString == null || jsonString.trim().isEmpty) {
    return const AppearanceOperationResult<AppearanceProfilesDocument>.error(
      message: 'Le fichier importé est vide.',
    );
  }

  // ==========================================================================
  // DÉCODAGE
  // ==========================================================================

  try {
    final AppearanceProfilesDocument imported =
        AppearanceProfilesService.decode(
      source: jsonString,
      fallback: currentProfiles,
      fallbackActiveMode: currentMode,
      fallbackActiveVisual: currentVisual,
    );

    // ========================================================================
    // PERSISTANCE
    // ========================================================================

    await _saveProfiles(imported.profiles);

    await preferences.setString(
      _activeModeKey,
      imported.activeMode.name,
    );

    await preferences.setString(
      _activeVisualKey,
      imported.activeVisual.name,
    );

    // ========================================================================
    // APPLICATION
    // ========================================================================

    await _applyWithoutSaving(
      imported.profiles.forCombined(
        imported.activeMode,
        imported.activeVisual,
      ),
    );

    return AppearanceOperationResult<AppearanceProfilesDocument>.success(
      data: imported,
      message: 'Configuration importée avec succès.',
    );
  } catch (error, stackTrace) {
    return AppearanceOperationResult<AppearanceProfilesDocument>.error(
      message: 'La configuration importée est invalide.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

Future<AppearanceOperationResult<String>> exportProfiles({
  String? fileName,
  bool pretty = true,
}) async {
  try {
    final AppearanceProfiles profiles = loadProfiles();

    return AppearanceProfilesService.exportProfiles(
      profiles: profiles,
      activeMode: _safeMode,
      activeVisual: _getActiveVisual(),
      fileName: fileName,
      pretty: pretty,
    );
  } catch (error, stackTrace) {
    return AppearanceOperationResult<String>.error(
      message: 'Impossible d’exporter la configuration.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
/*
  Future<AppearanceProfilesDocument?> importProfiles() async {
    final currentProfiles = loadProfiles();
    final currentMode = _safeMode;
    final currentVisual = _getActiveVisual();
    final jsonString = await AppearanceProfilesService.importJson();
    if (jsonString == null || jsonString.trim().isEmpty) {
      return null;
    }
    final imported = AppearanceProfilesService.decode(
      source: jsonString,
      fallback: currentProfiles,
      fallbackActiveMode: currentMode,
      fallbackActiveVisual: currentVisual,
    );
    await _saveProfiles(imported.profiles);
    await preferences.setString(_activeModeKey, imported.activeMode.name);
    await preferences.setString(_activeVisualKey, imported.activeVisual.name);
    await _applyWithoutSaving(
      imported.profiles
          .forCombined(imported.activeMode, imported.activeVisual),
    );
    return imported;
  }

  Future<String?> exportProfiles({String? fileName, bool pretty = true}) async {
    final profiles = loadProfiles();
    return AppearanceProfilesService.exportProfiles(
      profiles: profiles,
      activeMode: _safeMode,
      activeVisual: _getActiveVisual(),
      fileName: fileName,
      pretty: pretty,
    );
  }*/

  Future<void> _saveActiveSettings(AppearanceSettings settings) async {
    final profiles = loadProfiles();
    final mode = _parseThemeMode(settings.themeMode);
    final visual = _parseVisual(settings.visualStyle);
    final safeMode = mode == AppThemeMode.system ? AppThemeMode.dark : mode;
    final updated = profiles.updateCombined(
      safeMode,
      visual,
      settings.copyWith(themeMode: safeMode.name, visualStyle: visual.name),
    );
    await _saveProfiles(updated);
  }

  Future<void> _applyWithoutSaving(AppearanceSettings settings) async {
    final notifier = ref.read(glassThemeProvider.notifier);
    final themeMode = _parseThemeMode(settings.themeMode);
    final visual = _parseVisual(settings.visualStyle);
    final safeTheme = themeMode == AppThemeMode.system
        ? AppThemeMode.dark
        : themeMode;
    notifier.setThemeMode(safeTheme);
    notifier.setVisualStyle(visual);
    final glassStyle = _parseGlassStyle(settings.glassStyle);
    await notifier.setGlassStyle(glassStyle);
    await notifier.setAquaStyle(visual == GlassVisualStyle.aqua);
    await notifier.setEnableGradient(settings.enableGradient);
    final aquaColors = _toColors(_filterOrange(settings.aquaColors));
    final classicColors = _toColors(_filterOrange(settings.classicColors));
    if (aquaColors.isNotEmpty) {
      await notifier.setAquaGradient(aquaColors);
    }
    if (classicColors.isNotEmpty) {
      await notifier.setClassicGradient(classicColors);
    }
    final gradientDensity = settings.gradientDensity
        .round()
        .clamp(2, 4)
        .toDouble();
    await notifier.setGradientDensity(gradientDensity);
    await notifier.setGradientOpacity(settings.effectiveGradientOpacity);
    await notifier.setEnableBlur(settings.enableBlur);
    await notifier.setBlur(settings.effectiveBlur);
    await notifier.setEnableNoise(settings.enableNoise);
    await notifier.setNoise(settings.effectiveNoise);
  }

  GlassVisualStyle _getActiveVisual() {
    final value = preferences.getString(_activeVisualKey);
    if (value == null || value.isEmpty) {
      return GlassVisualStyle.classic;
    }
    return _parseVisual(value);
  }

  void _saveMigratedModes(String modeVal, String visualVal) {
    try {
      final m = _parseThemeMode(modeVal);
      preferences.setString(
        _activeModeKey,
        (m == AppThemeMode.system ? AppThemeMode.dark : m).name,
      );
      preferences.setString(_activeVisualKey, _parseVisual(visualVal).name);
    } catch (_) {
      preferences.setString(_activeModeKey, AppThemeMode.dark.name);
      preferences.setString(_activeVisualKey, GlassVisualStyle.classic.name);
    }
  }

  AppearanceProfiles _migrateSingleSettings(AppearanceSettings settings) {
    final defaults = defaultProfiles();
    final mode = _parseThemeMode(settings.themeMode);
    final visual = _parseVisual(settings.visualStyle);
    final cleaned = settings.copyWith(
      aquaColors: _filterOrange(settings.aquaColors),
      classicColors: _filterOrange(settings.classicColors),
    );
    if (mode == AppThemeMode.light) {
      return defaults.copyWith(
        light: cleaned.copyWith(themeMode: 'light', visualStyle: visual.name),
      );
    }
    if (mode == AppThemeMode.dark) {
      return defaults.copyWith(
        dark: cleaned.copyWith(themeMode: 'dark', visualStyle: visual.name),
      );
    }
    return defaults.copyWith(
      aqua: cleaned.copyWith(themeMode: 'light', visualStyle: 'aqua'),
      classic: cleaned.copyWith(themeMode: 'dark', visualStyle: 'classic'),
    );
  }

  bool _isProfilesJson(Map<String, dynamic> json) {
    return json.containsKey('aqua') ||
        json.containsKey('classic') ||
        json.containsKey('light') ||
        json.containsKey('dark');
  }

  List<int> _filterOrange(List<int> input) {
    if (input.isEmpty) {
      return input;
    }
    final filtered = input.where((c) {
      if (c == 0xFFFF9800) {
        return false;
      }
      if (c == 0xFFFFAB40) {
        return false;
      }
      if (c == 0xFFFF6D00) {
        return false;
      }
      if (c == Colors.orange.value) {
        return false;
      }
      if (c == Colors.orangeAccent.value) {
        return false;
      }
      if (c == Colors.deepOrange.value) {
        return false;
      }
      return true;
    }).toList();
    if (filtered.isEmpty) {
      return List<int>.from(AppConstants.defaultClassicColors);
    }
    return filtered;
  }

  AppearanceSettings _loadLegacySettings() {
    const defaults = AppearanceSettings();
    return defaults.copyWith(
      themeMode: _loadString(AppConstants.appearanceThemeModeKey, 'dark'),
      visualStyle: _loadString('appearance_visual_style', 'classic'),
      glassStyle: _loadString(
        AppConstants.appearanceGlassStyleKey,
        defaults.glassStyle,
      ),
      aquaColors: _filterOrange(
        _loadIntList(
          AppConstants.appearanceAquaColorsKey,
          defaults.aquaColors,
        ),
      ),
      classicColors: _filterOrange(
        _loadIntList(
          AppConstants.appearanceClassicColorsKey,
          defaults.classicColors,
        ),
      ),
      enableBlur: _loadBool(
        AppConstants.appearanceEnableBlurKey,
        defaults.enableBlur,
      ),
      blur: _loadDouble(AppConstants.appearanceBlurKey, defaults.blur),
      enableNoise: _loadBool(
        AppConstants.appearanceEnableNoiseKey,
        defaults.enableNoise,
      ),
      noise: _loadDouble(AppConstants.appearanceNoiseKey, defaults.noise),
      enableGradient: _loadBool(
        AppConstants.appearanceEnableGradientKey,
        defaults.enableGradient,
      ),
      gradientOpacity: _loadDouble(
        AppConstants.appearanceGradientOpacityKey,
        defaults.gradientOpacity,
      ),
      gradientDensity: _loadDouble(
        AppConstants.appearanceGradientDensityKey,
        defaults.gradientDensity,
      ),
      surfaceOpacity: _loadDouble(
        AppConstants.appearanceSurfaceOpacityKey,
        defaults.surfaceOpacity,
      ),
      borderRadius: _loadDouble(
        AppConstants.appearanceBorderRadiusKey,
        defaults.borderRadius,
      ),
      enableBorder: _loadBool(
        AppConstants.appearanceEnableBorderKey,
        defaults.enableBorder,
      ),
      borderOpacity: _loadDouble(
        AppConstants.appearanceBorderOpacityKey,
        defaults.borderOpacity,
      ),
      borderWidth: _loadDouble(
        AppConstants.appearanceBorderWidthKey,
        defaults.borderWidth,
      ),
      enableGlow: _loadBool(
        AppConstants.appearanceEnableGlowKey,
        defaults.enableGlow,
      ),
      glowOpacity: _loadDouble(
        AppConstants.appearanceGlowOpacityKey,
        defaults.glowOpacity,
      ),
      glowBlur: _loadDouble(
        AppConstants.appearanceGlowBlurKey,
        defaults.glowBlur,
      ),
      enableHover: _loadBool(
        AppConstants.appearanceEnableHoverKey,
        defaults.enableHover,
      ),
      hoverLift: _loadDouble(
        AppConstants.appearanceHoverLiftKey,
        defaults.hoverLift,
      ),
      enableShadow: _loadBool(
        AppConstants.appearanceEnableShadowKey,
        defaults.enableShadow,
      ),
      shadowOpacity: _loadDouble(
        AppConstants.appearanceShadowOpacityKey,
        defaults.shadowOpacity,
      ),
      shadowBlur: _loadDouble(
        AppConstants.appearanceShadowBlurKey,
        defaults.shadowBlur,
      ),
      shadowOffsetY: _loadDouble(
        AppConstants.appearanceShadowOffsetYKey,
        defaults.shadowOffsetY,
      ),
    );
  }

  Future<void> _removeLegacyKeys() async {
    const keys = <String>[
      AppConstants.appearanceThemeModeKey,
      AppConstants.appearanceGlassStyleKey,
      AppConstants.appearanceAquaColorsKey,
      AppConstants.appearanceClassicColorsKey,
      AppConstants.appearanceEnableBlurKey,
      AppConstants.appearanceBlurKey,
      AppConstants.appearanceEnableNoiseKey,
      AppConstants.appearanceNoiseKey,
      AppConstants.appearanceEnableGradientKey,
      AppConstants.appearanceGradientOpacityKey,
      AppConstants.appearanceGradientDensityKey,
      AppConstants.appearanceSurfaceOpacityKey,
      AppConstants.appearanceBorderRadiusKey,
      AppConstants.appearanceEnableBorderKey,
      AppConstants.appearanceBorderOpacityKey,
      AppConstants.appearanceBorderWidthKey,
      AppConstants.appearanceEnableGlowKey,
      AppConstants.appearanceGlowOpacityKey,
      AppConstants.appearanceGlowBlurKey,
      AppConstants.appearanceEnableHoverKey,
      AppConstants.appearanceHoverLiftKey,
      AppConstants.appearanceEnableShadowKey,
      AppConstants.appearanceShadowOpacityKey,
      AppConstants.appearanceShadowBlurKey,
      AppConstants.appearanceShadowOffsetYKey,
    ];
    for (final k in keys) {
      await preferences.remove(k);
    }
  }

  List<Color> _toColors(List<int> values) {
    return values.map(Color.new).toList(growable: false);
  }

  GlassStyle _parseGlassStyle(String value) {
    switch (value.toLowerCase()) {
      case 'transparentaqua':
      case 'transparent_aqua':
        return GlassStyle.transparentAqua;
      case 'solidaqua':
      case 'solid_aqua':
        return GlassStyle.solidAqua;
      case 'aqua':
        return GlassStyle.transparentAqua;
      case 'transparentred':
      case 'transparent_red':
        return GlassStyle.transparentRed;
      case 'transparentgreen':
      case 'transparent_green':
        return GlassStyle.transparentGreen;
      case 'solidclassic':
      case 'solid_classic':
        return GlassStyle.solidClassic;
      case 'classic':
        return GlassStyle.solidClassic;
      case 'opaquemat':
      case 'opaque_mat':
        return GlassStyle.opaqueMat;
      case 'opaqueheavy':
      case 'opaque_heavy':
        return GlassStyle.opaqueHeavy;
      case 'gradientopaque':
      case 'gradient_opaque':
        return GlassStyle.gradientOpaque;
      case 'customgradient':
      case 'custom_gradient':
        return GlassStyle.customGradient;
      case 'classicsb':
      case 'classic_sb':
        return GlassStyle.classicSb;
      case 'custom':
        return GlassStyle.custom;
      case 'ghost':
        return GlassStyle.transparentAqua;
      default:
        return GlassStyle.transparentAqua;
    }
  }

  AppThemeMode _parseThemeMode(String value) {
    switch (value.toLowerCase()) {
      case 'dark':
        return AppThemeMode.dark;
      case 'light':
        return AppThemeMode.light;
      case 'system':
        return AppThemeMode.system;
      case 'aqua':
        return AppThemeMode.light;
      case 'classic':
        return AppThemeMode.dark;
      default:
        return AppThemeMode.dark;
    }
  }

  GlassVisualStyle _parseVisual(String value) {
    switch (value.toLowerCase()) {
      case 'aqua':
        return GlassVisualStyle.aqua;
      case 'classic':
        return GlassVisualStyle.classic;
      default:
        return GlassVisualStyle.classic;
    }
  }

  String _loadString(String key, String fallback) {
    final v = preferences.getString(key);
    if (v == null || v.isEmpty) {
      return fallback;
    }
    return v;
  }

  bool _loadBool(String key, bool fallback) {
    return preferences.getBool(key) ?? fallback;
  }

  double _loadDouble(String key, double fallback) {
    return preferences.getDouble(key) ?? fallback;
  }

  List<int> _loadIntList(String key, List<int> fallback) {
    final values = preferences.getStringList(key);
    if (values == null || values.isEmpty) {
      return List<int>.from(fallback);
    }
    final result = <int>[];
    for (final val in values) {
      final p = int.tryParse(val);
      if (p != null) {
        result.add(p);
      }
    }
    if (result.isEmpty) {
      return List<int>.from(fallback);
    }
    return _filterOrange(result);
  }
}