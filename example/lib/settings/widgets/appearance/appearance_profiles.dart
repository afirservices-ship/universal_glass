import 'dart:convert';
import 'package:universal_glass/glass.dart';
import 'appearance_settings.dart';

class AppearanceProfiles {
  final AppearanceSettings aqua;
  final AppearanceSettings classic;
  final AppearanceSettings light;
  final AppearanceSettings dark;

  const AppearanceProfiles({
    required this.aqua,
    required this.classic,
    required this.light,
    required this.dark,
  });

  AppThemeMode _safe(AppThemeMode mode) =>
      mode == AppThemeMode.system ? AppThemeMode.dark : mode;

  AppearanceSettings forMode(AppThemeMode mode) {
    final safe = _safe(mode);
    switch (safe) {
      case AppThemeMode.light:
        return light;
      case AppThemeMode.dark:
        return dark;
      case AppThemeMode.system:
        return dark; // jamais atteint
    }
  }

  AppearanceSettings forCombined(AppThemeMode mode, GlassVisualStyle visual) {
    final safe = _safe(mode);
    // 4 combinaisons vraies, pas de copyWith qui mélange les couleurs
    if (visual == GlassVisualStyle.aqua) {
      return safe == AppThemeMode.light ? light : aqua;
    } else {
      return safe == AppThemeMode.dark ? dark : classic;
    }
  }

  AppearanceProfiles updateMode(
    AppThemeMode mode,
    AppearanceSettings settings,
  ) {
    final safe = _safe(mode);
    switch (safe) {
      case AppThemeMode.light:
        return copyWith(light: settings);
      case AppThemeMode.dark:
        return copyWith(dark: settings);
      case AppThemeMode.system:
        return copyWith(dark: settings);
    }
  }

  AppearanceProfiles updateCombined(
    AppThemeMode mode,
    GlassVisualStyle visual,
    AppearanceSettings settings,
  ) {
    final safe = _safe(mode);
    if (visual == GlassVisualStyle.aqua) {
      if (safe == AppThemeMode.light) {
        return copyWith(light: settings, aqua: settings);
      } else {
        return copyWith(aqua: settings);
      }
    } else {
      if (safe == AppThemeMode.dark) {
        return copyWith(dark: settings, classic: settings);
      } else {
        return copyWith(classic: settings);
      }
    }
  }

  AppearanceProfiles copyWith({
    AppearanceSettings? aqua,
    AppearanceSettings? classic,
    AppearanceSettings? light,
    AppearanceSettings? dark,
  }) {
    return AppearanceProfiles(
      aqua: aqua ?? this.aqua,
      classic: classic ?? this.classic,
      light: light ?? this.light,
      dark: dark ?? this.dark,
    );
  }

  Map<String, dynamic> toJson() => {
    'aqua': aqua.toJson(),
    'classic': classic.toJson(),
    'light': light.toJson(),
    'dark': dark.toJson(),
  };
  String encode() => jsonEncode(toJson());

  static AppearanceProfiles decode(
    String source, {
    required AppearanceProfiles fallback,
  }) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map) return fallback;
      return fromJson(Map<String, dynamic>.from(decoded), fallback: fallback);
    } catch (_) {
      return fallback;
    }
  }

  static AppearanceProfiles fromJson(
    Map<String, dynamic> json, {
    required AppearanceProfiles fallback,
  }) {
    return AppearanceProfiles(
      aqua: _readProfile(json['aqua'], fallback.aqua),
      classic: _readProfile(json['classic'], fallback.classic),
      light: _readProfile(json['light'], fallback.light),
      dark: _readProfile(json['dark'], fallback.dark),
    );
  }

  static AppearanceSettings _readProfile(
    dynamic value,
    AppearanceSettings fallback,
  ) {
    if (value is! Map) return fallback;
    try {
      final s = AppearanceSettings.fromJson(Map<String, dynamic>.from(value));
      // filtre orange à la lecture
      if (s.classicColors.any((c) => c == 0xFFFF9800 || c == 0xFFFFAB40)) {
        return fallback;
      }
      return s;
    } catch (_) {
      return fallback;
    }
  }
}
