
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

@immutable
class AppearanceTooltipSettings {
  final bool enabled;
  final bool enableBlur;
  final double blur;
  final double backgroundOpacity;
  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;
  final double borderRadius;
  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;
  final double horizontalPadding;
  final double verticalPadding;
  final double maxWidth;
  final double waitDuration;
  final double showDuration;

  // === COULEURS ===
  final Color titleColor;
  final Color bodyColor;
  final Color infoIconColor;
  final Color warnIconColor;

  const AppearanceTooltipSettings({
    this.enabled = AppConstants.tooltipDefaultEnabled,
    this.enableBlur = AppConstants.tooltipDefaultEnableBlur,
    this.blur = AppConstants.tooltipDefaultBlur,
    this.backgroundOpacity = AppConstants.tooltipDefaultBackgroundOpacity,
    this.enableBorder = AppConstants.tooltipDefaultEnableBorder,
    this.borderOpacity = AppConstants.tooltipDefaultBorderOpacity,
    this.borderWidth = AppConstants.tooltipDefaultBorderWidth,
    this.borderRadius = AppConstants.tooltipDefaultBorderRadius,
    this.enableShadow = AppConstants.tooltipDefaultEnableShadow,
    this.shadowOpacity = AppConstants.tooltipDefaultShadowOpacity,
    this.shadowBlur = AppConstants.tooltipDefaultShadowBlur,
    this.shadowOffsetY = AppConstants.tooltipDefaultShadowOffsetY,
    this.horizontalPadding = AppConstants.tooltipDefaultHorizontalPadding,
    this.verticalPadding = AppConstants.tooltipDefaultVerticalPadding,
    this.maxWidth = AppConstants.tooltipDefaultMaxWidth,
    this.waitDuration = AppConstants.tooltipDefaultWaitDuration,
    this.showDuration = AppConstants.tooltipDefaultShowDuration,
    this.titleColor = const Color(0xFF000000),
    this.bodyColor = const Color(0xDD000000),
    this.infoIconColor = const Color(0xFF107573),
    this.warnIconColor = const Color(0xFFD32F2F),
  });

  AppearanceTooltipSettings copyWith({
    bool? enabled,
    bool? enableBlur,
    double? blur,
    double? backgroundOpacity,
    bool? enableBorder,
    double? borderOpacity,
    double? borderWidth,
    double? borderRadius,
    bool? enableShadow,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetY,
    double? horizontalPadding,
    double? verticalPadding,
    double? maxWidth,
    double? waitDuration,
    double? showDuration,
    Color? titleColor,
    Color? bodyColor,
    Color? infoIconColor,
    Color? warnIconColor,
  }) {
    return AppearanceTooltipSettings(
      enabled: enabled?? this.enabled,
      enableBlur: enableBlur?? this.enableBlur,
      blur: blur?? this.blur,
      backgroundOpacity: backgroundOpacity?? this.backgroundOpacity,
      enableBorder: enableBorder?? this.enableBorder,
      borderOpacity: borderOpacity?? this.borderOpacity,
      borderWidth: borderWidth?? this.borderWidth,
      borderRadius: borderRadius?? this.borderRadius,
      enableShadow: enableShadow?? this.enableShadow,
      shadowOpacity: shadowOpacity?? this.shadowOpacity,
      shadowBlur: shadowBlur?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY?? this.shadowOffsetY,
      horizontalPadding: horizontalPadding?? this.horizontalPadding,
      verticalPadding: verticalPadding?? this.verticalPadding,
      maxWidth: maxWidth?? this.maxWidth,
      waitDuration: waitDuration?? this.waitDuration,
      showDuration: showDuration?? this.showDuration,
      titleColor: titleColor?? this.titleColor,
      bodyColor: bodyColor?? this.bodyColor,
      infoIconColor: infoIconColor?? this.infoIconColor,
      warnIconColor: warnIconColor?? this.warnIconColor,
    );
  }

  // EFFECTIVE
  double get effectiveBlur =>!enabled ||!enableBlur? 0.0 : blur;
  double get effectiveBackgroundOpacity =>!enabled? 0.0 : backgroundOpacity;
  double get effectiveBorderOpacity =>!enabled ||!enableBorder? 0.0 : borderOpacity;
  double get effectiveBorderWidth =>!enabled ||!enableBorder? 0.0 : borderWidth;
  double get effectiveBorderRadius =>!enabled? 0.0 : borderRadius;
  double get effectiveShadowOpacity =>!enabled ||!enableShadow? 0.0 : shadowOpacity;
  double get effectiveShadowBlur =>!enabled ||!enableShadow? 0.0 : shadowBlur;
  double get effectiveShadowOffsetY =>!enabled ||!enableShadow? 0.0 : shadowOffsetY;
  double get effectiveHorizontalPadding =>!enabled? 0.0 : horizontalPadding;
  double get effectiveVerticalPadding =>!enabled? 0.0 : verticalPadding;
  double get effectiveMaxWidth =>!enabled? 0.0 : maxWidth;
  double get effectiveWaitDuration =>!enabled? 0.0 : waitDuration;
  double get effectiveShowDuration =>!enabled? 0.0 : showDuration;

  // Couleurs effectives - tombent sur transparent si disabled
  Color get effectiveTitleColor =>!enabled? Colors.transparent : titleColor;
  Color get effectiveBodyColor =>!enabled? Colors.transparent : bodyColor;
  Color get effectiveInfoIconColor =>!enabled? Colors.transparent : infoIconColor;
  Color get effectiveWarnIconColor =>!enabled? Colors.transparent : warnIconColor;

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'enableBlur': enableBlur,
    'blur': blur,
    'backgroundOpacity': backgroundOpacity,
    'enableBorder': enableBorder,
    'borderOpacity': borderOpacity,
    'borderWidth': borderWidth,
    'borderRadius': borderRadius,
    'enableShadow': enableShadow,
    'shadowOpacity': shadowOpacity,
    'shadowBlur': shadowBlur,
    'shadowOffsetY': shadowOffsetY,
    'horizontalPadding': horizontalPadding,
    'verticalPadding': verticalPadding,
    'maxWidth': maxWidth,
    'waitDuration': waitDuration,
    'showDuration': showDuration,
    'titleColor': titleColor.toARGB32(),
    'bodyColor': bodyColor.toARGB32(),
    'infoIconColor': infoIconColor.toARGB32(),
    'warnIconColor': warnIconColor.toARGB32(),
  };

  factory AppearanceTooltipSettings.fromJson(Map<String, dynamic> json) {
    return AppearanceTooltipSettings(
      enabled: _readBool(json, 'enabled', AppConstants.tooltipDefaultEnabled),
      enableBlur: _readBool(json, 'enableBlur', AppConstants.tooltipDefaultEnableBlur),
      blur: _readDouble(json, 'blur', AppConstants.tooltipDefaultBlur),
      backgroundOpacity: _readDouble(json, 'backgroundOpacity', AppConstants.tooltipDefaultBackgroundOpacity),
      enableBorder: _readBool(json, 'enableBorder', AppConstants.tooltipDefaultEnableBorder),
      borderOpacity: _readDouble(json, 'borderOpacity', AppConstants.tooltipDefaultBorderOpacity),
      borderWidth: _readDouble(json, 'borderWidth', AppConstants.tooltipDefaultBorderWidth),
      borderRadius: _readDouble(json, 'borderRadius', AppConstants.tooltipDefaultBorderRadius),
      enableShadow: _readBool(json, 'enableShadow', AppConstants.tooltipDefaultEnableShadow),
      shadowOpacity: _readDouble(json, 'shadowOpacity', AppConstants.tooltipDefaultShadowOpacity),
      shadowBlur: _readDouble(json, 'shadowBlur', AppConstants.tooltipDefaultShadowBlur),
      shadowOffsetY: _readDouble(json, 'shadowOffsetY', AppConstants.tooltipDefaultShadowOffsetY),
      horizontalPadding: _readDouble(json, 'horizontalPadding', AppConstants.tooltipDefaultHorizontalPadding),
      verticalPadding: _readDouble(json, 'verticalPadding', AppConstants.tooltipDefaultVerticalPadding),
      maxWidth: _readDouble(json, 'maxWidth', AppConstants.tooltipDefaultMaxWidth),
      waitDuration: _readDouble(json, 'waitDuration', AppConstants.tooltipDefaultWaitDuration),
      showDuration: _readDouble(json, 'showDuration', AppConstants.tooltipDefaultShowDuration),
      titleColor: _readColor(json, 'titleColor', const Color(0xFF000000)),
      bodyColor: _readColor(json, 'bodyColor', const Color(0xDD000000)),
      infoIconColor: _readColor(json, 'infoIconColor', const Color(0xFF107573)),
      warnIconColor: _readColor(json, 'warnIconColor', const Color(0xFFD32F2F)),
    );
  }

  static bool _readBool(Map<String, dynamic> json, String key, bool fallback) => json[key] is bool? json[key] as bool : fallback;
  static double _readDouble(Map<String, dynamic> json, String key, double fallback) => json[key] is num? (json[key] as num).toDouble() : fallback;
  static Color _readColor(Map<String, dynamic> json, String key, Color fallback) {
    final v = json[key];
    if (v is int) return Color(v);
    return fallback;
  }
}