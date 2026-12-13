
import 'package:flutter/foundation.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/models/appearance_operator_settings.dart';

import 'models/appearance_app_bar_settings.dart';
import 'models/appearance_button_settings.dart';
import 'models/appearance_component_settings.dart';
import 'models/appearance_form_settings.dart';
import 'models/appearance_input_settings.dart';
import 'models/appearance_toast_settings.dart';
import 'models/appearance_tooltip_settings.dart';

export 'models/appearance_app_bar_settings.dart';
export 'models/appearance_button_settings.dart';
export 'models/appearance_component_settings.dart';
export 'models/appearance_form_settings.dart';
export 'models/appearance_input_settings.dart';
export 'models/appearance_toast_settings.dart';
export 'models/appearance_tooltip_settings.dart';

@immutable
class AppearanceSettings {
  final String themeMode;
  final String visualStyle;
  final String glassStyle;

  final List<int> aquaColors;
  final List<int> classicColors;

  final bool enableBlur;
  final double blur;
  final bool enableNoise;
  final double noise;
  final bool enableGradient;
  final double gradientOpacity;
  final double gradientDensity;
  final double surfaceOpacity;
  final double borderRadius;
  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;
  final bool enableGlow;
  final double glowOpacity;
  final double glowBlur;
  final bool enableHover;
  final double hoverLift;
  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;

  final AppearanceAppBarSettings appBar;
  final AppearanceButtonSettings button;
  final AppearanceComponentSettings component;
  final AppearanceInputSettings input;
  final AppearanceFormSettings form;
  final AppearanceToastSettings toast;
  final AppearanceTooltipSettings tooltip;
  final AppearanceOperatorSettings operator;

  final GlassControlTransform transform;

  // PLUS DE AppConstants ici, valeurs en dur sans orange
  static const _darkColors = [
    0xFF2C2C2E,
    0xFF3A3A3C,
    0xFF48484A,
  ];

  static const _blueColors = [
    0xFF007AFF,
    0xFF5AC8FA,
  ];

  const AppearanceSettings({
    this.themeMode = 'dark',
    this.visualStyle = 'classic',
    this.glassStyle = 'solidClassic',
    this.aquaColors = _blueColors,
    this.classicColors = _darkColors,
    this.enableBlur = true,
    this.blur = 20,
    this.enableNoise = false,
    this.noise = 0,
    this.enableGradient = true,
    this.gradientOpacity = 1,
    this.gradientDensity = 3,
    this.surfaceOpacity = 0.85,
    this.borderRadius = 16,
    this.enableBorder = true,
    this.borderOpacity = 0.15,
    this.borderWidth = 1,
    this.enableGlow = false,
    this.glowOpacity = 0,
    this.glowBlur = 0,
    this.enableHover = true,
    this.hoverLift = 2,
    this.enableShadow = true,
    this.shadowOpacity = 0.2,
    this.shadowBlur = 16,
    this.shadowOffsetY = 8,
    this.appBar = const AppearanceAppBarSettings(),
    this.button = const AppearanceButtonSettings(),
    this.component = const AppearanceComponentSettings(),
    this.input = const AppearanceInputSettings(),
    this.form = const AppearanceFormSettings(),
    this.toast = const AppearanceToastSettings(),
    this.tooltip = const AppearanceTooltipSettings(),
    this.operator = const AppearanceOperatorSettings(),
    this.transform = const GlassControlTransform.flat(),
  });

  AppearanceSettings copyWith({
    String? themeMode,
    String? visualStyle,
    String? glassStyle,
    List<int>? aquaColors,
    List<int>? classicColors,
    bool? enableBlur,
    double? blur,
    bool? enableNoise,
    double? noise,
    bool? enableGradient,
    double? gradientOpacity,
    double? gradientDensity,
    double? surfaceOpacity,
    double? borderRadius,
    bool? enableBorder,
    double? borderOpacity,
    double? borderWidth,
    bool? enableGlow,
    double? glowOpacity,
    double? glowBlur,
    bool? enableHover,
    double? hoverLift,
    bool? enableShadow,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetY,
    AppearanceAppBarSettings? appBar,
    AppearanceButtonSettings? button,
    AppearanceComponentSettings? component,
    AppearanceInputSettings? input,
    AppearanceFormSettings? form,
    AppearanceToastSettings? toast,
    AppearanceTooltipSettings? tooltip,
    AppearanceOperatorSettings? operator,
    GlassControlTransform? transform,
  }) {
    return AppearanceSettings(
      themeMode: themeMode ?? this.themeMode,
      visualStyle: visualStyle ?? this.visualStyle,
      glassStyle: glassStyle ?? this.glassStyle,
      aquaColors: aquaColors ?? this.aquaColors,
      classicColors: classicColors ?? this.classicColors,
      enableBlur: enableBlur ?? this.enableBlur,
      blur: blur ?? this.blur,
      enableNoise: enableNoise ?? this.enableNoise,
      noise: noise ?? this.noise,
      enableGradient: enableGradient ?? this.enableGradient,
      gradientOpacity: gradientOpacity ?? this.gradientOpacity,
      gradientDensity: gradientDensity ?? this.gradientDensity,
      surfaceOpacity: surfaceOpacity ?? this.surfaceOpacity,
      borderRadius: borderRadius ?? this.borderRadius,
      enableBorder: enableBorder ?? this.enableBorder,
      borderOpacity: borderOpacity ?? this.borderOpacity,
      borderWidth: borderWidth ?? this.borderWidth,
      enableGlow: enableGlow ?? this.enableGlow,
      glowOpacity: glowOpacity ?? this.glowOpacity,
      glowBlur: glowBlur ?? this.glowBlur,
      enableHover: enableHover ?? this.enableHover,
      hoverLift: hoverLift ?? this.hoverLift,
      enableShadow: enableShadow ?? this.enableShadow,
      shadowOpacity: shadowOpacity ?? this.shadowOpacity,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      appBar: appBar ?? this.appBar,
      button: button ?? this.button,
      component: component ?? this.component,
      input: input ?? this.input,
      form: form ?? this.form,
      toast: toast ?? this.toast,
      tooltip: tooltip ?? this.tooltip,
      operator: operator ?? this.operator,
      transform: transform ?? this.transform,
    );
  }

  // ==========================================================================
  // EFFECTIVE
  // ==========================================================================

  double get effectiveBlur => !enableBlur ? 0.0 : blur;

  double get effectiveNoise => !enableNoise ? 0.0 : noise;

  double get effectiveGradientOpacity =>
      !enableGradient ? 0.0 : gradientOpacity;

  double get effectiveGradientDensity =>
      !enableGradient ? 0.0 : gradientDensity;

  double get effectiveSurfaceOpacity => surfaceOpacity;

  double get effectiveBorderRadius => borderRadius;

  double get effectiveBorderOpacity =>
      !enableBorder ? 0.0 : borderOpacity;

  double get effectiveBorderWidth =>
      !enableBorder ? 0.0 : borderWidth;

  double get effectiveGlowOpacity =>
      !enableGlow ? 0.0 : glowOpacity;

  double get effectiveGlowBlur =>
      !enableGlow ? 0.0 : glowBlur;

  double get effectiveHoverLift =>
      !enableHover ? 0.0 : hoverLift;

  double get effectiveShadowOpacity =>
      !enableShadow ? 0.0 : shadowOpacity;

  double get effectiveShadowBlur =>
      !enableShadow ? 0.0 : shadowBlur;

  double get effectiveShadowOffsetY =>
      !enableShadow ? 0.0 : shadowOffsetY;

  AppearanceComponentSettings get effectiveComponent => component;

  List<int> get activeColors {
    if (visualStyle.toLowerCase() == 'classic')
      // ignore: curly_braces_in_flow_control_structures
      return List<int>.unmodifiable(_filterOrange(classicColors));

    if (visualStyle.toLowerCase() == 'aqua')
      // ignore: curly_braces_in_flow_control_structures
      return List<int>.unmodifiable(_filterOrange(aquaColors));

    switch (glassStyle.toLowerCase()) {
      case 'solidclassic':
      case 'classic':
      case 'opaquemat':
      case 'opaqueheavy':
      case 'gradientopaque':
      case 'classicsb':
        return List<int>.unmodifiable(_filterOrange(classicColors));

      default:
        return List<int>.unmodifiable(_filterOrange(aquaColors));
    }
  }

  static List<int> _filterOrange(List<int> input) {
    final filtered = input
        .where(
          (c) =>
              c != 0xFFFF9800 &&
              c != 0xFFFFAB40 &&
              c != 0xFFFF6D00 &&
              c != 0xFFFFA500,
        )
        .toList();

    return filtered.isEmpty
        ? List<int>.from(_darkColors)
        : filtered;
  }

  // ==========================================================================
  // SERIALIZATION
  // ==========================================================================

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode == 'system' ? 'dark' : themeMode,
      'visualStyle': visualStyle,
      'glassStyle': glassStyle,
      'aquaColors': List<int>.from(_filterOrange(aquaColors)),
      'classicColors': List<int>.from(_filterOrange(classicColors)),
      'enableBlur': enableBlur,
      'blur': blur,
      'enableNoise': enableNoise,
      'noise': noise,
      'enableGradient': enableGradient,
      'gradientOpacity': gradientOpacity,
      'gradientDensity': gradientDensity,
      'surfaceOpacity': surfaceOpacity,
      'borderRadius': borderRadius,
      'enableBorder': enableBorder,
      'borderOpacity': borderOpacity,
      'borderWidth': borderWidth,
      'enableGlow': enableGlow,
      'glowOpacity': glowOpacity,
      'glowBlur': glowBlur,
      'enableHover': enableHover,
      'hoverLift': hoverLift,
      'enableShadow': enableShadow,
      'shadowOpacity': shadowOpacity,
      'shadowBlur': shadowBlur,
      'shadowOffsetY': shadowOffsetY,
      'appBar': appBar.toJson(),
      'button': button.toJson(),
      'component': component.toJson(),
      'input': input.toJson(),
      'form': form.toJson(),
      'toast': toast.toJson(),
      'tooltip': tooltip.toJson(),
      'operator': operator.toJson(),
      'transform': transform.toJson(),
    };
  }

  factory AppearanceSettings.fromJson(
    Map<String, dynamic> json,
  ) {
    return AppearanceSettings(
      themeMode: _readString(
        json,
        'themeMode',
        'dark',
      ),
      visualStyle: _readString(
        json,
        'visualStyle',
        'classic',
      ),
      glassStyle: _readString(
        json,
        'glassStyle',
        'solidClassic',
      ),
      aquaColors: _readIntList(
        json,
        'aquaColors',
        _blueColors,
      ),
      classicColors: _readIntList(
        json,
        'classicColors',
        _darkColors,
      ),
      enableBlur: _readBool(
        json,
        'enableBlur',
        true,
      ),
      blur: _readDouble(
        json,
        'blur',
        20,
      ),
      enableNoise: _readBool(
        json,
        'enableNoise',
        false,
      ),
      noise: _readDouble(
        json,
        'noise',
        0,
      ),
      enableGradient: _readBool(
        json,
        'enableGradient',
        true,
      ),
      gradientOpacity: _readDouble(
        json,
        'gradientOpacity',
        1,
      ),
      gradientDensity: _readDouble(
        json,
        'gradientDensity',
        3,
      ),
      surfaceOpacity: _readDouble(
        json,
        'surfaceOpacity',
        0.85,
      ),
      borderRadius: _readDouble(
        json,
        'borderRadius',
        16,
      ),
      enableBorder: _readBool(
        json,
        'enableBorder',
        true,
      ),
      borderOpacity: _readDouble(
        json,
        'borderOpacity',
        0.15,
      ),
      borderWidth: _readDouble(
        json,
        'borderWidth',
        1,
      ),
      enableGlow: _readBool(
        json,
        'enableGlow',
        false,
      ),
      glowOpacity: _readDouble(
        json,
        'glowOpacity',
        0,
      ),
      glowBlur: _readDouble(
        json,
        'glowBlur',
        0,
      ),
      enableHover: _readBool(
        json,
        'enableHover',
        true,
      ),
      hoverLift: _readDouble(
        json,
        'hoverLift',
        2,
      ),
      enableShadow: _readBool(
        json,
        'enableShadow',
        true,
      ),
      shadowOpacity: _readDouble(
        json,
        'shadowOpacity',
        0.2,
      ),
      shadowBlur: _readDouble(
        json,
        'shadowBlur',
        16,
      ),
      shadowOffsetY: _readDouble(
        json,
        'shadowOffsetY',
        8,
      ),
      appBar: AppearanceAppBarSettings.fromJson(
        _readMap(json, 'appBar'),
      ),
      button: AppearanceButtonSettings.fromJson(
        _readMap(json, 'button'),
      ),
      component: AppearanceComponentSettings.fromJson(
        _readMap(json, 'component'),
      ),
      input: AppearanceInputSettings.fromJson(
        _readMap(json, 'input'),
      ),
      form: AppearanceFormSettings.fromJson(
        _readMap(json, 'form'),
      ),
      toast: AppearanceToastSettings.fromJson(
        _readMap(json, 'toast'),
      ),
      tooltip: AppearanceTooltipSettings.fromJson(
        _readMap(json, 'tooltip'),
      ),
      operator: AppearanceOperatorSettings.fromJson(
        _readMap(json, 'operator'),
      ),
      transform: json['transform'] != null
          ? GlassControlTransform.fromJson(
              Map<String, dynamic>.from(
                json['transform'],
              ),
            )
          : const GlassControlTransform.flat(),
    );
  }

  // ==========================================================================
  // JSON HELPERS
  // ==========================================================================

  static String _readString(
    Map<String, dynamic> json,
    String key,
    String fallback,
  ) {
    final dynamic value = json[key];

    if (value is String && value.isNotEmpty) {
      if (value.toLowerCase() == 'system') {
        return 'dark';
      }

      return value;
    }

    return fallback;
  }

  static bool _readBool(
    Map<String, dynamic> json,
    String key,
    bool fallback,
  ) {
    final dynamic value = json[key];

    if (value is bool) {
      return value;
    }

    return fallback;
  }

  static double _readDouble(
    Map<String, dynamic> json,
    String key,
    double fallback,
  ) {
    final dynamic value = json[key];

    if (value is num) {
      final double result = value.toDouble();

      if (result.isFinite) {
        return result;
      }
    }

    return fallback;
  }

  static List<int> _readIntList(
    Map<String, dynamic> json,
    String key,
    List<int> fallback,
  ) {
    final dynamic value = json[key];

    if (value is List) {
      final List<int> result = <int>[];

      for (final dynamic item in value) {
        if (item is int) {
          if (item == 0xFFFF9800 ||
              item == 0xFFFFAB40 ||
              item == 0xFFFF6D00 ||
              item == 0xFFFFA500)
            // ignore: curly_braces_in_flow_control_structures
            continue;

          result.add(item);
        } else if (item is num) {
          final v = item.toInt();

          if (v == 0xFFFF9800 ||
              v == 0xFFFFAB40 ||
              v == 0xFFFF6D00 ||
              v == 0xFFFFA500)
            // ignore: curly_braces_in_flow_control_structures
            continue;

          result.add(v);
        }
      }

      if (result.isNotEmpty) {
        return List<int>.unmodifiable(result);
      }
    }

    return List<int>.unmodifiable(
      _filterOrange(fallback),
    );
  }

  static Map<String, dynamic> _readMap(
    Map<String, dynamic> json,
    String key,
  ) {
    final dynamic value = json[key];

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return <String, dynamic>{};
  }
}

