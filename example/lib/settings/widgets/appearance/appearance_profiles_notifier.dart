import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'appearance_controller.dart';
import 'appearance_operation_result.dart';
import 'appearance_profiles.dart';
import 'appearance_profiles_codec.dart';
import 'appearance_settings.dart';

final appearanceControllerProvider = Provider<AppearanceController>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppearanceController(ref, prefs);
});

class AppearanceProfilesNotifier extends Notifier<AppearanceProfiles> {
  late final AppearanceController _controller;

  AppThemeMode get _safeMode {
    final AppThemeMode mode = _controller.activeMode;
    return mode == AppThemeMode.system ? AppThemeMode.dark : mode;
  }

  @override
  AppearanceProfiles build() {
    _controller = ref.read(appearanceControllerProvider);
    return _controller.loadProfiles();
  }

  // ===========================================================================
  // ACTIVE APPEARANCE
  // ===========================================================================

  AppThemeMode get activeMode => _safeMode;

  GlassVisualStyle get activeVisual => _controller.activeVisual;

  void refresh() {
    state = _controller.loadProfiles();
  }

  // ===========================================================================
  // LOAD
  // ===========================================================================

  AppearanceSettings loadForMode(AppThemeMode mode) {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    return _controller.loadForMode(safe);
  }

  AppearanceSettings loadForCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
  ) {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    return _controller.loadForCombined(safe, visual);
  }

  AppearanceSettings loadActive() => _controller.load();

  AppearanceSettings profileForMode(AppThemeMode mode) {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    return state.forMode(safe);
  }

  AppearanceSettings profileForCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
  ) {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    return state.forCombined(safe, visual);
  }

  AppearanceSettings get activeProfile =>
      state.forCombined(_safeMode, _controller.activeVisual);

  // ===========================================================================
  // UPDATE PROFILE
  // ===========================================================================

  Future<AppearanceSettings> updateProfile(
    AppThemeMode mode,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? _safeMode : mode;

    final AppearanceSettings updated =
        await _controller.updateProfile(safe, updater);

    state = state.updateMode(safe, updated);

    return updated;
  }

  Future<AppearanceSettings> updateProfileCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? _safeMode : mode;

    final AppearanceSettings updated =
        await _controller.updateProfileCombined(
      safe,
      visual,
      updater,
    );

    state = state.updateCombined(
      safe,
      visual,
      updated,
    );

    return updated;
  }

  Future<AppearanceSettings> update(
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    return updateProfileCombined(
      _safeMode,
      _controller.activeVisual,
      updater,
    );
  }

  // ===========================================================================
  // SILENT UPDATE
  // ===========================================================================

  Future<AppearanceSettings> updateForModeSilently(
    AppThemeMode mode,
    AppearanceSettings Function(AppearanceSettings) updater,
  ) async {
    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    final AppearanceSettings updated =
        await _controller.updateProfileSilently(
      safe,
      updater,
    );

    state = state.updateMode(
      safe,
      updated,
    );

    // Maintient également le profil combiné actif à jour afin que le preview
    // suive immédiatement les modifications silencieuses.
    state = state.updateCombined(
      safe,
      _controller.activeVisual,
      updated,
    );

    return updated;
  }

  // ===========================================================================
  // THEME / VISUAL
  // ===========================================================================

  Future<AppearanceSettings> changeThemeMode(
    AppThemeMode mode,
  ) async {
    final AppearanceSettings settings =
        await _controller.changeThemeMode(
      mode == AppThemeMode.system ? AppThemeMode.dark : mode,
    );

    state = _controller.loadProfiles();

    return settings;
  }

  Future<AppearanceSettings> changeVisualStyle(
    GlassVisualStyle style,
  ) async {
    final AppearanceSettings settings =
        await _controller.changeVisualStyle(style);

    state = _controller.loadProfiles();

    return settings;
  }

  // ===========================================================================
  // GLASS STYLE
  // ===========================================================================

  Future<AppearanceSettings> updateActiveGlassStyle(
    GlassStyle style,
  ) {
    return update(
      (settings) => settings.copyWith(
        glassStyle: style.name,
      ),
    );
  }

  Future<AppearanceSettings> updateGlassStyle(
    AppThemeMode mode,
    GlassStyle style,
  ) {
    return updateProfile(
      mode,
      (settings) => settings.copyWith(
        glassStyle: style.name,
      ),
    );
  }

  Future<AppearanceSettings> changeGlassStyle(
    String glassStyle,
  ) {
    return update(
      (settings) => settings.copyWith(
        glassStyle: glassStyle,
      ),
    );
  }

  Future<AppearanceSettings> changeGlassStyleForMode(
    AppThemeMode mode,
    String glassStyle,
  ) {
    return updateProfile(
      mode,
      (settings) => settings.copyWith(
        glassStyle: glassStyle,
      ),
    );
  }

  // ===========================================================================
  // AQUA COLORS
  // ===========================================================================

  Future<AppearanceSettings> setAquaColors(
    List<int> colors,
  ) {
    return update(
      (settings) => settings.copyWith(
        aquaColors: List<int>.from(colors),
      ),
    );
  }

  Future<AppearanceSettings> setAquaColorsForMode(
    AppThemeMode mode,
    List<int> colors,
  ) {
    return updateProfile(
      mode,
      (settings) => settings.copyWith(
        aquaColors: List<int>.from(colors),
      ),
    );
  }

  Future<AppearanceSettings> updateAquaColors(
    AppThemeMode mode,
    List<int> colors,
  ) {
    return setAquaColorsForMode(
      mode,
      colors,
    );
  }

  // ===========================================================================
  // CLASSIC COLORS
  // ===========================================================================

  Future<AppearanceSettings> setClassicColors(
    List<int> colors,
  ) {
    return update(
      (settings) => settings.copyWith(
        classicColors: List<int>.from(colors),
      ),
    );
  }

  Future<AppearanceSettings> setClassicColorsForMode(
    AppThemeMode mode,
    List<int> colors,
  ) {
    return updateProfile(
      mode,
      (settings) => settings.copyWith(
        classicColors: List<int>.from(colors),
      ),
    );
  }

  Future<AppearanceSettings> updateClassicColors(
    AppThemeMode mode,
    List<int> colors,
  ) {
    return setClassicColorsForMode(
      mode,
      colors,
    );
  }

  // ===========================================================================
  // SINGLE COLOR
  // ===========================================================================

  Future<AppearanceSettings> setColor({
    required bool aqua,
    required int index,
    required int color,
  }) {
    return update(
      (settings) => _updateColor(
        settings,
        aqua: aqua,
        index: index,
        color: color,
      ),
    );
  }

  Future<AppearanceSettings> setColorForMode({
    required AppThemeMode mode,
    required bool aqua,
    required int index,
    required int color,
  }) {
    return updateProfile(
      mode,
      (settings) => _updateColor(
        settings,
        aqua: aqua,
        index: index,
        color: color,
      ),
    );
  }

  // ===========================================================================
  // IMPORT
  // ===========================================================================

  Future<AppearanceOperationResult<AppearanceProfilesDocument>>
      importProfiles() async {
    final AppearanceOperationResult<AppearanceProfilesDocument> result =
        await _controller.importProfiles();

    // -------------------------------------------------------------------------
    // Seul un import réussi modifie le state.
    // -------------------------------------------------------------------------

    if (result.isSuccess && result.data != null) {
      state = result.data!.profiles;
    }

    return result;
  }

  // ===========================================================================
  // EXPORT
  // ===========================================================================

  Future<AppearanceOperationResult<String>> exportProfiles({
    String? fileName,
    bool pretty = true,
  }) {
    return _controller.exportProfiles(
      fileName: fileName,
      pretty: pretty,
    );
  }

  // ===========================================================================
  // RESET
  // ===========================================================================

  Future<void> resetProfiles() async {
    final AppearanceProfiles profiles =
        await _controller.resetProfiles();

    state = profiles;
  }

  Future<void> reset() => resetProfiles();

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  AppearanceSettings _updateColor(
    AppearanceSettings settings, {
    required bool aqua,
    required int index,
    required int color,
  }) {
    if (aqua) {
      final List<int> colors =
          List<int>.from(settings.aquaColors);

      if (index >= 0 && index < colors.length) {
        colors[index] = color;
      }

      return settings.copyWith(
        aquaColors: colors,
      );
    }

    final List<int> colors =
        List<int>.from(settings.classicColors);

    if (index >= 0 && index < colors.length) {
      colors[index] = color;
    }

    return settings.copyWith(
      classicColors: colors,
    );
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

final appearanceProfilesProvider =
    NotifierProvider<AppearanceProfilesNotifier, AppearanceProfiles>(
  AppearanceProfilesNotifier.new,
);

final appearanceProfileProvider =
    Provider.family<AppearanceSettings, AppThemeMode>(
  (ref, mode) {
    final AppearanceProfiles profiles =
        ref.watch(appearanceProfilesProvider);

    final AppThemeMode safe =
        mode == AppThemeMode.system ? AppThemeMode.dark : mode;

    return profiles.forMode(safe);
  },
);

final appearanceProfileCombinedProvider =
    Provider.family<
        AppearanceSettings,
        (AppThemeMode, GlassVisualStyle)
      >(
  (
    ref,
    record,
  ) {
    final AppearanceProfiles profiles =
        ref.watch(appearanceProfilesProvider);

    final AppThemeMode safeMode =
        record.$1 == AppThemeMode.system
            ? AppThemeMode.dark
            : record.$1;

    return profiles.forCombined(
      safeMode,
      record.$2,
    );
  },
);

final activeAppearanceProfileProvider =
    Provider<AppearanceSettings>(
  (ref) {
    final AppearanceProfiles profiles =
        ref.watch(appearanceProfilesProvider);

    final AppearanceController controller =
        ref.read(appearanceControllerProvider);

    final AppThemeMode safeMode =
        controller.activeMode == AppThemeMode.system
            ? AppThemeMode.dark
            : controller.activeMode;

    return profiles.forCombined(
      safeMode,
      controller.activeVisual,
    );
  },
);