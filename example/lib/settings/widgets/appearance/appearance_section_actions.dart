import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'appearance_controller.dart';
import 'appearance_settings.dart';
import 'widgets/appearance_color_picker.dart';

typedef AppearanceSettingsUpdater =
    AppearanceSettings Function(AppearanceSettings);

class AppearanceSectionActions {
  AppearanceSectionActions({
    required this.ref,
    required this.controller,
    required this.getSelectedAppearance,
    required this.getSelectedVisual,
    required this.isMounted,
    required this.onSavingChanged,
    required this.onError,
    this.onThemeChanged,
  });

  final Ref ref;
  final AppearanceController controller;
  final AppThemeMode Function() getSelectedAppearance;
  final GlassVisualStyle Function() getSelectedVisual;
  final bool Function() isMounted;
  final void Function(bool) onSavingChanged;
  final void Function(String?) onError;
  final VoidCallback? onThemeChanged;

  Future<void> _saveQueue = Future.value();
  int _pendingUpdates = 0;

  AppearanceSettings get _settings {
    final profiles = ref.read(appearanceProfilesProvider);
    return profiles.forCombined(
      getSelectedAppearance() == AppThemeMode.system
          ? controller.activeMode
          : getSelectedAppearance(),
      getSelectedVisual(),
    );
  }

  void dispose() {}

  AppThemeMode get _editableProfileMode {
    final m = getSelectedAppearance();
    if (m == AppThemeMode.system) return AppThemeMode.light;
    return m;
  }

    Future<void> update(AppearanceSettingsUpdater change) async {
    if (!isMounted()) return;
    _pendingUpdates++;
    if (_pendingUpdates == 1) onSavingChanged(true);
    onError(null);
    final profileMode = _editableProfileMode;
    final visual = getSelectedVisual();
    _saveQueue = _saveQueue.then((_) async {
      try {
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfileCombined(profileMode, visual, change);
        
        // PUSH vers le moteur Glass
        final fresh = ref.read(appearanceProfilesProvider)
            .forCombined(profileMode, visual);
        debugPrint('PUSH transform ${fresh.transform.relief} -> glassTheme');
        await ref.read(glassThemeProvider.notifier)
            .setDefaultTransform(fresh.transform);

        if (isMounted()) onThemeChanged?.call();
      } catch (e) {
        if (isMounted()) onError(e.toString());
      } finally {
        _pendingUpdates--;
        if (_pendingUpdates <= 0) {
          _pendingUpdates = 0;
          if (isMounted()) onSavingChanged(false);
        }
      }
    });
    await _saveQueue;
  }

  Future<void> changeThemeMode(
    AppThemeMode mode, {
    VoidCallback? onCompleted,
  }) async {
    if (!isMounted()) return;
    onSavingChanged(true);
    onError(null);
    try {
      await controller.changeThemeMode(mode);
      if (!isMounted()) return;
      onCompleted?.call();
      onSavingChanged(false);
      onThemeChanged?.call();
    } catch (e) {
      if (!isMounted()) return;
      onSavingChanged(false);
      onError(e.toString());
    }
  }

  Future<void> changeVisualStyle(
    GlassVisualStyle style, {
    VoidCallback? onCompleted,
  }) async {
    if (!isMounted()) return;
    onSavingChanged(true);
    onError(null);
    try {
      await controller.changeVisualStyle(style);
      if (!isMounted()) return;
      onCompleted?.call();
      onSavingChanged(false);
      onThemeChanged?.call();
    } catch (e) {
      if (!isMounted()) return;
      onSavingChanged(false);
      onError(e.toString());
    }
  }

  Future<void> applyPreset(GlassPreset preset) async {
    if (!isMounted()) return;
    final AppThemeMode targetMode;
    final GlassVisualStyle targetVisual;
    switch (preset) {
      case GlassPreset.aquaFrost:
        targetMode = AppThemeMode.light;
        targetVisual = GlassVisualStyle.aqua;
        break;
      case GlassPreset.classicDark:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;
      case GlassPreset.classicSb:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;
      case GlassPreset.light:
        targetMode = AppThemeMode.light;
        targetVisual = GlassVisualStyle.aqua;
        break;
      case GlassPreset.dark:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;
    }
    final targetSettings = ref
        .read(appearanceProfilesProvider)
        .forCombined(targetMode, targetVisual);
    late final AppearanceSettings settings;
    switch (preset) {
      case GlassPreset.aquaFrost:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.light.name,
          visualStyle: GlassVisualStyle.aqua.name,
          glassStyle: GlassStyle.transparentAqua.name,
          enableBlur: true,
          blur: 20,
          enableNoise: true,
          noise: .3,
          enableGlow: true,
          glowOpacity: .25,
          glowBlur: 30,
          surfaceOpacity: .85,
        );
        break;
      case GlassPreset.classicDark:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.opaqueMat.name,
          enableBlur: false,
          enableNoise: false,
          enableBorder: true,
          borderOpacity: .3,
          surfaceOpacity: .95,
        );
        break;
      case GlassPreset.classicSb:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.classicSb.name,
          enableBlur: false,
          enableNoise: false,
          enableGlow: false,
          enableShadow: true,
          shadowBlur: 24,
          shadowOpacity: .25,
          shadowOffsetY: 12,
          surfaceOpacity: 1,
          borderRadius: 26,
          enableBorder: true,
          borderWidth: 1,
          borderOpacity: .3,
          gradientOpacity: 1,
        );
        break;
      case GlassPreset.light:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.light.name,
          visualStyle: GlassVisualStyle.aqua.name,
          glassStyle: GlassStyle.solidClassic.name,
          surfaceOpacity: .9,
          enableShadow: true,
          enableBlur: false,
        );
        break;
      case GlassPreset.dark:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.opaqueMat.name,
          surfaceOpacity: .95,
          enableShadow: true,
          enableBlur: true,
          blur: 10,
        );
        break;
    }
    if (!isMounted()) return;
    onSavingChanged(true);
    onError(null);
    try {
      await ref
          .read(appearanceProfilesProvider.notifier)
          .updateProfileCombined(targetMode, targetVisual, (_) => settings);
      if (!isMounted()) return;
      if (getSelectedAppearance() == targetMode &&
          getSelectedVisual() == targetVisual) {
        await controller.changeThemeMode(targetMode);
        await controller.changeVisualStyle(targetVisual);
      }
      onSavingChanged(false);
      onThemeChanged?.call();
    } catch (e) {
      if (!isMounted()) return;
      onSavingChanged(false);
      onError(e.toString());
    }
  }

  Future<void> changeGlassStyle(GlassStyle style) async =>
      await update((s) => s.copyWith(glassStyle: style.name));

  Future<void> changeColor(int index, Color color, bool aqua) async {
    final settings = _settings;
    final colors = List<int>.from(
      aqua ? settings.aquaColors : settings.classicColors,
    );
    if (index < 0 || index >= colors.length) return;
    colors[index] = color.value;
    await update(
      (c) => aqua
          ? c.copyWith(aquaColors: colors)
          : c.copyWith(classicColors: colors),
    );
  }

  Future<void> pickColor(BuildContext context, int index, bool aqua) async {
    final settings = _settings;
    final values = aqua ? settings.aquaColors : settings.classicColors;
    if (index < 0 || index >= values.length) return;
    final color = await AppearanceColorPicker.show(
      context,
      initialColor: Color(values[index]),
    );
    if (color == null || !isMounted()) return;
    await changeColor(index, color, aqua);
  }

  Future<void> updateAppBar({
    bool? enabled,
    bool? useGradientBackground,
    bool? compactMode,
    double? height,
    bool clearHeight = false,
    double? actionBackgroundOpacity,
    double? actionAccentOpacity,
    double? actionBorderOpacity,
    double? actionBorderWidth,
    double? actionShadowOpacity,
    double? actionShadowBlur,
    double? actionShadowOffsetY,
    double? shadowOpacity,
  }) async {
    await update(
      (s) => s.copyWith(
        appBar: s.appBar.copyWith(
          enabled: enabled,
          useGradientBackground: useGradientBackground,
          compactMode: compactMode,
          height: height,
          clearHeight: clearHeight,
          actionBackgroundOpacity: actionBackgroundOpacity,
          actionAccentOpacity: actionAccentOpacity,
          actionBorderOpacity: actionBorderOpacity,
          actionBorderWidth: actionBorderWidth,
          actionShadowOpacity: actionShadowOpacity,
          actionShadowBlur: actionShadowBlur,
          actionShadowOffsetY: actionShadowOffsetY,
          shadowOpacity: shadowOpacity,
        ),
      ),
    );
  }

  Future<void> setAppBarEnabled(bool v) => updateAppBar(enabled: v);
  Future<void> setAppBarGradientBackground(bool v) =>
      updateAppBar(useGradientBackground: v);
  Future<void> setAppBarCompactMode(bool v) => updateAppBar(compactMode: v);
  Future<void> setAppBarHeight(double? v) =>
      updateAppBar(height: v, clearHeight: v == null);
  Future<void> resetAppBarHeight() => updateAppBar(clearHeight: true);
  Future<void> updateAppBarActions({
    double? backgroundOpacity,
    double? accentOpacity,
    double? borderOpacity,
    double? borderWidth,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetY,
  }) => updateAppBar(
    actionBackgroundOpacity: backgroundOpacity,
    actionAccentOpacity: accentOpacity,
    actionBorderOpacity: borderOpacity,
    actionBorderWidth: borderWidth,
    actionShadowOpacity: shadowOpacity,
    actionShadowBlur: shadowBlur,
    actionShadowOffsetY: shadowOffsetY,
  );
  Future<void> setAppBarShadowOpacity(double v) =>
      updateAppBar(shadowOpacity: v);

  Future<void> reset() async {
    if (!isMounted()) return;
    onSavingChanged(true);
    onError(null);
    try {
      await ref.read(appearanceProfilesProvider.notifier).resetProfiles();
      if (!isMounted()) return;
      onSavingChanged(false);
      onThemeChanged?.call();
    } catch (e) {
      if (!isMounted()) return;
      onSavingChanged(false);
      onError(e.toString());
    }
  }
}
