import 'dart:convert';

import 'package:universal_glass/glass.dart';

import 'appearance_profiles.dart';
import 'appearance_settings.dart';

class AppearanceProfilesDocument {
  const AppearanceProfilesDocument({
    required this.profiles,
    required this.activeMode,
    required this.activeVisual,
  });

  final AppearanceProfiles profiles;
  final AppThemeMode activeMode;
  final GlassVisualStyle activeVisual;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'activeMode': activeMode.name,
      'activeVisual': activeVisual.name,
      'profiles': profiles.toJson(),
    };
  }
}

class AppearanceProfilesCodec {
  AppearanceProfilesCodec._();

  static const String type =
      'universal_glass_appearance_profiles';

  /// Version actuelle du format d'export.
  ///
  /// Version 3 :
  /// - invalide les anciennes configurations concernées par les anciennes
  ///   couleurs orange ;
  /// - conserve les quatre profils Aqua / Classic / Light / Dark.
  static const int version = 3;

  // ===========================================================================
  // ENCODE
  // ===========================================================================

  static String encode({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
    bool pretty = true,
  }) {
    final Map<String, dynamic> map = toMap(
      profiles: profiles,
      activeMode: activeMode,
      activeVisual: activeVisual,
    );

    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(map);
    }

    return jsonEncode(map);
  }

  static Map<String, dynamic> toMap({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
  }) {
    return <String, dynamic>{
      'type': type,
      'version': version,
      'activeMode': _encodeActiveMode(activeMode),
      'activeVisual': activeVisual.name,
      'profiles': <String, dynamic>{
        'aqua': _settingsToMap(profiles.aqua),
        'classic': _settingsToMap(profiles.classic),
        'light': _settingsToMap(profiles.light),
        'dark': _settingsToMap(profiles.dark),
      },
    };
  }

  // ===========================================================================
  // DECODE
  // ===========================================================================

  static AppearanceProfilesDocument decode({
    required String source,
    required AppearanceProfiles fallback,
    AppThemeMode fallbackActiveMode = AppThemeMode.system,
    GlassVisualStyle fallbackActiveVisual = GlassVisualStyle.aqua,
  }) {
    if (source.trim().isEmpty) {
      throw const FormatException(
        'Le fichier d’apparence est vide.',
      );
    }

    final dynamic decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException(
        'Le fichier d’apparence est invalide.',
      );
    }

    return fromMap(
      Map<String, dynamic>.from(decoded),
      fallback: fallback,
      fallbackActiveMode: fallbackActiveMode,
      fallbackActiveVisual: fallbackActiveVisual,
    );
  }

  static AppearanceProfilesDocument fromMap(
    Map<String, dynamic> json, {
    required AppearanceProfiles fallback,
    AppThemeMode fallbackActiveMode = AppThemeMode.system,
    GlassVisualStyle fallbackActiveVisual = GlassVisualStyle.aqua,
  }) {
    final dynamic profilesValue = json['profiles'] ?? json;

    if (profilesValue is! Map) {
      throw const FormatException(
        'La section "profiles" est absente ou invalide.',
      );
    }

    final Map<String, dynamic> profilesJson =
        Map<String, dynamic>.from(profilesValue);

    final AppearanceProfiles profiles = AppearanceProfiles(
      aqua: _readProfile(
        profilesJson['aqua'],
        fallback.aqua,
        AppThemeMode.light,
        GlassVisualStyle.aqua,
      ),
      classic: _readProfile(
        profilesJson['classic'],
        fallback.classic,
        AppThemeMode.dark,
        GlassVisualStyle.classic,
      ),
      light: _readProfile(
        profilesJson['light'],
        fallback.light,
        AppThemeMode.light,
        GlassVisualStyle.aqua,
      ),
      dark: _readProfile(
        profilesJson['dark'],
        fallback.dark,
        AppThemeMode.dark,
        GlassVisualStyle.classic,
      ),
    );

    final AppThemeMode activeMode = _readActiveMode(
      json['activeMode'],
      fallbackActiveMode,
    );

    final GlassVisualStyle activeVisual = _readActiveVisual(
      json['activeVisual'],
      fallbackActiveVisual,
    );

    return AppearanceProfilesDocument(
      profiles: profiles,
      activeMode: activeMode,
      activeVisual: activeVisual,
    );
  }

  // ===========================================================================
  // SETTINGS
  // ===========================================================================

  static Map<String, dynamic> _settingsToMap(
    AppearanceSettings settings,
  ) {
    return <String, dynamic>{
      'themeMode':
          settings.themeMode == 'system'
              ? 'dark'
              : settings.themeMode,
      'visualStyle': settings.visualStyle,
      'glassStyle': settings.glassStyle,
      'aquaColors': List<int>.from(settings.aquaColors),
      'classicColors': List<int>.from(
        _filterOrange(settings.classicColors),
      ),
      'enableBlur': settings.enableBlur,
      'blur': settings.blur,
      'enableNoise': settings.enableNoise,
      'noise': settings.noise,
      'enableGradient': settings.enableGradient,
      'gradientOpacity': settings.gradientOpacity,
      'gradientDensity': settings.gradientDensity,
      'surfaceOpacity': settings.surfaceOpacity,
      'borderRadius': settings.borderRadius,
      'enableBorder': settings.enableBorder,
      'borderOpacity': settings.borderOpacity,
      'borderWidth': settings.borderWidth,
      'enableGlow': settings.enableGlow,
      'glowOpacity': settings.glowOpacity,
      'glowBlur': settings.glowBlur,
      'enableHover': settings.enableHover,
      'hoverLift': settings.hoverLift,
      'enableShadow': settings.enableShadow,
      'shadowOpacity': settings.shadowOpacity,
      'shadowBlur': settings.shadowBlur,
      'shadowOffsetY': settings.shadowOffsetY,
    };
  }

  // ===========================================================================
  // MODE
  // ===========================================================================

  static String _encodeActiveMode(AppThemeMode mode) {
    if (mode == AppThemeMode.system) {
      return AppThemeMode.dark.name;
    }

    return mode.name;
  }

  static AppThemeMode _safeMode(AppThemeMode mode) {
    return mode == AppThemeMode.system
        ? AppThemeMode.dark
        : mode;
  }

  static AppThemeMode _readActiveMode(
    dynamic value,
    AppThemeMode fallback,
  ) {
    if (value is! String) {
      return _safeMode(fallback);
    }

    switch (value.toLowerCase().trim()) {
      case 'light':
        return AppThemeMode.light;

      case 'dark':
        return AppThemeMode.dark;

      case 'system':
        return AppThemeMode.dark;

      case 'aqua':
        return AppThemeMode.light;

      case 'classic':
        return AppThemeMode.dark;

      default:
        return _safeMode(fallback);
    }
  }

  // ===========================================================================
  // VISUAL STYLE
  // ===========================================================================

  static GlassVisualStyle _readActiveVisual(
    dynamic value,
    GlassVisualStyle fallback,
  ) {
    if (value is! String) {
      return fallback;
    }

    switch (value.toLowerCase().trim()) {
      case 'aqua':
        return GlassVisualStyle.aqua;

      case 'classic':
        return GlassVisualStyle.classic;

      default:
        return fallback;
    }
  }

  // ===========================================================================
  // PROFILE
  // ===========================================================================

  static AppearanceSettings _readProfile(
    dynamic value,
    AppearanceSettings fallback,
    AppThemeMode expectedMode,
    GlassVisualStyle expectedVisual,
  ) {
    if (value is! Map) {
      return fallback;
    }

    try {
      final Map<String, dynamic> json =
          Map<String, dynamic>.from(value);

      final AppearanceSettings decoded =
          AppearanceSettings.fromJson(json);

      if (_containsLegacyOrange(decoded.classicColors)) {
        return fallback;
      }

      return decoded.copyWith(
        themeMode: expectedMode.name,
        visualStyle: expectedVisual.name,
      );
    } catch (_) {
      return fallback;
    }
  }

  // ===========================================================================
  // LEGACY COLOR CLEANUP
  // ===========================================================================

  static List<int> _filterOrange(List<int> input) {
    return input
        .where(
          (int color) =>
              color != 0xFFFF9800 &&
              color != 0xFFFFAB40 &&
              color != 0xFFFF6D00,
        )
        .toList();
  }

  static bool _containsLegacyOrange(List<int> colors) {
    return colors.any(
      (int color) =>
          color == 0xFFFF9800 ||
          color == 0xFFFFAB40 ||
          color == 0xFFFF6D00,
    );
  }
}