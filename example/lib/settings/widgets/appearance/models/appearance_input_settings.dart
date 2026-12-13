import 'package:flutter/foundation.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// APPEARANCE INPUT SETTINGS
/// ============================================================================
///
/// Réglages d'apparence pour les inputs glass.
/// Stocke les valeurs brutes + expose les `effective*` qui tiennent compte
/// de `enabled` et des toggles.
///
/// Utilisé avec `AppearanceInputToGlassStyle.toGlassStyle()` pour produire
/// un [GlassInputStyle].
@immutable
class AppearanceInputSettings {
  // --------------------------------------------------------------------------
  // GLOBAL
  // --------------------------------------------------------------------------
  /// Si l'input est activé.
  final bool enabled;

  // --------------------------------------------------------------------------
  // SURFACE GLASS
  // --------------------------------------------------------------------------
  /// Active le flou verre.
  final bool enableBlur;

  /// Intensité du flou.
  final double blur;

  /// Opacité du fond verre.
  final double backgroundOpacity;

  // --------------------------------------------------------------------------
  // BORDURE
  // --------------------------------------------------------------------------
  /// Active la bordure verre.
  final bool enableBorder;

  /// Opacité de la bordure.
  final double borderOpacity;

  /// Épaisseur de la bordure.
  final double borderWidth;

  /// Rayon des coins.
  final double borderRadius;

  // --------------------------------------------------------------------------
  // OMBRE
  // --------------------------------------------------------------------------
  /// Active l'ombre portée.
  final bool enableShadow;

  /// Opacité de l'ombre.
  final double shadowOpacity;

  /// Flou de l'ombre.
  final double shadowBlur;

  /// Décalage vertical de l'ombre.
  final double shadowOffsetY;

  // --------------------------------------------------------------------------
  // INTERACTION
  // --------------------------------------------------------------------------
  /// Active l'effet hover / lift.
  final bool enableHover;

  /// Élévation au hover.
  final double hoverLift;

  // --------------------------------------------------------------------------
  // LAYOUT
  // --------------------------------------------------------------------------
  /// Hauteur totale du champ.
  final double fieldHeight;

  /// Padding horizontal interne.
  final double horizontalPadding;

  /// Padding vertical interne.
  final double verticalPadding;

  /// Taille de la police du texte saisi.
  final double fontSize;

  // --------------------------------------------------------------------------
  // OFFSETS - EXPOSÉS
  // --------------------------------------------------------------------------
  /// Décalage vertical fin du texte (corrige le centrage optique).
  final double textOffsetY;

  /// Décalage vertical fin du hint / placeholder.
  final double hintOffsetY;

  /// Décalage horizontal fin du texte et du hint.
  final double textOffsetX;

  const AppearanceInputSettings({
    this.enabled = AppConstants.inputDefaultEnabled,
    this.enableBlur = AppConstants.inputDefaultEnableBlur,
    this.blur = AppConstants.inputDefaultBlur,
    this.backgroundOpacity = AppConstants.inputDefaultBackgroundOpacity,
    this.enableBorder = AppConstants.inputDefaultEnableBorder,
    this.borderOpacity = AppConstants.inputDefaultBorderOpacity,
    this.borderWidth = AppConstants.inputDefaultBorderWidth,
    this.borderRadius = AppConstants.inputDefaultBorderRadius,
    this.enableShadow = AppConstants.inputDefaultEnableShadow,
    this.shadowOpacity = AppConstants.inputDefaultShadowOpacity,
    this.shadowBlur = AppConstants.inputDefaultShadowBlur,
    this.shadowOffsetY = AppConstants.inputDefaultShadowOffsetY,
    this.enableHover = AppConstants.inputDefaultEnableHover,
    this.hoverLift = AppConstants.inputDefaultHoverLift,
    this.fieldHeight = AppConstants.inputDefaultFieldHeight,
    this.horizontalPadding = AppConstants.inputDefaultHorizontalPadding,
    this.verticalPadding = AppConstants.inputDefaultVerticalPadding,
    this.fontSize = AppConstants.inputDefaultFontSize,
    this.textOffsetY = AppConstants.inputDefaultTextOffsetY,
    this.hintOffsetY = AppConstants.inputDefaultHintOffsetY,
    this.textOffsetX = AppConstants.inputDefaultTextOffsetX,
  });

  /// Crée une copie avec les champs modifiés
  AppearanceInputSettings copyWith({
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
    bool? enableHover,
    double? hoverLift,
    double? fieldHeight,
    double? horizontalPadding,
    double? verticalPadding,
    double? fontSize,
    double? textOffsetY,
    double? hintOffsetY,
    double? textOffsetX,
  }) {
    return AppearanceInputSettings(
      enabled: enabled ?? this.enabled,
      enableBlur: enableBlur ?? this.enableBlur,
      blur: blur ?? this.blur,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      enableBorder: enableBorder ?? this.enableBorder,
      borderOpacity: borderOpacity ?? this.borderOpacity,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      enableShadow: enableShadow ?? this.enableShadow,
      shadowOpacity: shadowOpacity ?? this.shadowOpacity,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      enableHover: enableHover ?? this.enableHover,
      hoverLift: hoverLift ?? this.hoverLift,
      fieldHeight: fieldHeight ?? this.fieldHeight,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      fontSize: fontSize ?? this.fontSize,
      textOffsetY: textOffsetY ?? this.textOffsetY,
      hintOffsetY: hintOffsetY ?? this.hintOffsetY,
      textOffsetX: textOffsetX ?? this.textOffsetX,
    );
  }

  // ===========================================================================
  // EFFECTIVE
  // ===========================================================================
  double get effectiveBlur => !enabled || !enableBlur ? 0.0 : blur;
  double get effectiveBackgroundOpacity => !enabled ? 0.0 : backgroundOpacity;
  double get effectiveBorderOpacity =>
      !enabled || !enableBorder ? 0.0 : borderOpacity;
  double get effectiveBorderWidth =>
      !enabled || !enableBorder ? 0.0 : borderWidth;
  double get effectiveBorderRadius => !enabled ? 0.0 : borderRadius;
  double get effectiveShadowOpacity =>
      !enabled || !enableShadow ? 0.0 : shadowOpacity;
  double get effectiveShadowBlur =>
      !enabled || !enableShadow ? 0.0 : shadowBlur;
  double get effectiveShadowOffsetY =>
      !enabled || !enableShadow ? 0.0 : shadowOffsetY;
  double get effectiveHoverLift => !enabled || !enableHover ? 0.0 : hoverLift;
  double get effectiveFieldHeight =>
      !enabled ? AppConstants.minFieldHeight : fieldHeight;
  double get effectiveHorizontalPadding => !enabled ? 0.0 : horizontalPadding;
  double get effectiveVerticalPadding => !enabled ? 0.0 : verticalPadding;
  double get effectiveFontSize => !enabled ? 0.0 : fontSize;

  /// Décalage vertical effectif du texte.
  double get effectiveTextOffsetY => !enabled ? 0.0 : textOffsetY;

  /// Décalage vertical effectif du hint.
  double get effectiveHintOffsetY => !enabled ? 0.0 : hintOffsetY;

  /// Décalage horizontal effectif du texte/hint.
  double get effectiveTextOffsetX => !enabled ? 0.0 : textOffsetX;

  // ===========================================================================
  // SERIALIZATION
  // ===========================================================================
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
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
      'enableHover': enableHover,
      'hoverLift': hoverLift,
      'fieldHeight': fieldHeight,
      'horizontalPadding': horizontalPadding,
      'verticalPadding': verticalPadding,
      'fontSize': fontSize,
      'textOffsetY': textOffsetY,
      'hintOffsetY': hintOffsetY,
      'textOffsetX': textOffsetX,
    };
  }

  factory AppearanceInputSettings.fromJson(Map<String, dynamic> json) {
    return AppearanceInputSettings(
      enabled: _readBool(json, 'enabled', AppConstants.inputDefaultEnabled),
      enableBlur: _readBool(
        json,
        'enableBlur',
        AppConstants.inputDefaultEnableBlur,
      ),
      blur: _readDouble(json, 'blur', AppConstants.inputDefaultBlur),
      backgroundOpacity: _readDouble(
        json,
        'backgroundOpacity',
        AppConstants.inputDefaultBackgroundOpacity,
      ),
      enableBorder: _readBool(
        json,
        'enableBorder',
        AppConstants.inputDefaultEnableBorder,
      ),
      borderOpacity: _readDouble(
        json,
        'borderOpacity',
        AppConstants.inputDefaultBorderOpacity,
      ),
      borderWidth: _readDouble(
        json,
        'borderWidth',
        AppConstants.inputDefaultBorderWidth,
      ),
      borderRadius: _readDouble(
        json,
        'borderRadius',
        AppConstants.inputDefaultBorderRadius,
      ),
      enableShadow: _readBool(
        json,
        'enableShadow',
        AppConstants.inputDefaultEnableShadow,
      ),
      shadowOpacity: _readDouble(
        json,
        'shadowOpacity',
        AppConstants.inputDefaultShadowOpacity,
      ),
      shadowBlur: _readDouble(
        json,
        'shadowBlur',
        AppConstants.inputDefaultShadowBlur,
      ),
      shadowOffsetY: _readDouble(
        json,
        'shadowOffsetY',
        AppConstants.inputDefaultShadowOffsetY,
      ),
      enableHover: _readBool(
        json,
        'enableHover',
        AppConstants.inputDefaultEnableHover,
      ),
      hoverLift: _readDouble(
        json,
        'hoverLift',
        AppConstants.inputDefaultHoverLift,
      ),
      fieldHeight: _readDouble(
        json,
        'fieldHeight',
        AppConstants.inputDefaultFieldHeight,
      ),
      horizontalPadding: _readDouble(
        json,
        'horizontalPadding',
        AppConstants.inputDefaultHorizontalPadding,
      ),
      verticalPadding: _readDouble(
        json,
        'verticalPadding',
        AppConstants.inputDefaultVerticalPadding,
      ),
      fontSize: _readDouble(
        json,
        'fontSize',
        AppConstants.inputDefaultFontSize,
      ),
      textOffsetY: _readDouble(
        json,
        'textOffsetY',
        AppConstants.inputDefaultTextOffsetY,
      ),
      hintOffsetY: _readDouble(
        json,
        'hintOffsetY',
        AppConstants.inputDefaultHintOffsetY,
      ),
      textOffsetX: _readDouble(
        json,
        'textOffsetX',
        AppConstants.inputDefaultTextOffsetX,
      ),
    );
  }

  static bool _readBool(Map<String, dynamic> json, String key, bool fallback) {
    final dynamic value = json[key];
    return value is bool ? value : fallback;
  }

  static double _readDouble(
    Map<String, dynamic> json,
    String key,
    double fallback,
  ) {
    final dynamic value = json[key];
    return value is num ? value.toDouble() : fallback;
  }
}
