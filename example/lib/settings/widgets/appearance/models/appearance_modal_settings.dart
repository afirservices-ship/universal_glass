import 'package:flutter/foundation.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// APPEARANCE MODAL SETTINGS
/// ============================================================================
///
/// Configuration visuelle, dimensionnelle et comportementale des Modals Glass.
///
/// Cette classe ne contient aucune logique d'application.
/// Elle représente uniquement les valeurs configurées par le système
/// d'apparence.
///
/// Les valeurs `effective...` permettent de neutraliser les effets visuels
/// lorsque le Modal est désactivé sans modifier les valeurs configurées.
///
/// Les paramètres propres au contenu du Modal (`title`, `subtitle`, `child`,
/// `actions`, etc.) restent gérés directement par [GlassModal].
@immutable
class AppearanceModalSettings {
  // ===========================================================================
  // STATE
  // ===========================================================================

  final bool enabled;

  // ===========================================================================
  // BLUR
  // ===========================================================================

  final bool enableBlur;
  final double blur;

  // ===========================================================================
  // BACKGROUND
  // ===========================================================================

  final double backgroundOpacity;

  // ===========================================================================
  // BORDER
  // ===========================================================================

  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;
  final double borderRadius;

  // ===========================================================================
  // SHADOW
  // ===========================================================================

  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;

  // ===========================================================================
  // LAYOUT
  // ===========================================================================

  final double width;
  final double maxWidth;
  final double height;
  final double maxHeight;
  final double horizontalPadding;
  final double verticalPadding;

  // ===========================================================================
  // BEHAVIOR
  // ===========================================================================

  final bool barrierDismissible;
  final bool showCloseButton;

  // ===========================================================================
  // BARRIER
  // ===========================================================================

  final double barrierOpacity;

  // ===========================================================================
  // CONSTRUCTOR
  // ===========================================================================

  const AppearanceModalSettings({
    this.enabled = AppConstants.modalDefaultEnabled,
    this.enableBlur = AppConstants.modalDefaultEnableBlur,
    this.blur = AppConstants.modalDefaultBlur,
    this.backgroundOpacity = AppConstants.modalDefaultBackgroundOpacity,
    this.enableBorder = AppConstants.modalDefaultEnableBorder,
    this.borderOpacity = AppConstants.modalDefaultBorderOpacity,
    this.borderWidth = AppConstants.modalDefaultBorderWidth,
    this.borderRadius = AppConstants.modalDefaultBorderRadius,
    this.enableShadow = AppConstants.modalDefaultEnableShadow,
    this.shadowOpacity = AppConstants.modalDefaultShadowOpacity,
    this.shadowBlur = AppConstants.modalDefaultShadowBlur,
    this.shadowOffsetY = AppConstants.modalDefaultShadowOffsetY,
    this.width = AppConstants.modalDefaultWidth,
    this.maxWidth = AppConstants.modalDefaultMaxWidth,
    this.height = AppConstants.modalDefaultHeight,
    this.maxHeight = AppConstants.modalDefaultMaxHeight,
    this.horizontalPadding = AppConstants.modalDefaultHorizontalPadding,
    this.verticalPadding = AppConstants.modalDefaultVerticalPadding,
    this.barrierDismissible = AppConstants.modalDefaultBarrierDismissible,
    this.showCloseButton = AppConstants.modalDefaultShowCloseButton,
    this.barrierOpacity = AppConstants.modalDefaultBarrierOpacity,
  });

  // ===========================================================================
  // COPY WITH
  // ===========================================================================

  AppearanceModalSettings copyWith({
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
    double? width,
    double? maxWidth,
    double? height,
    double? maxHeight,
    double? horizontalPadding,
    double? verticalPadding,
    bool? barrierDismissible,
    bool? showCloseButton,
    double? barrierOpacity,
  }) {
    return AppearanceModalSettings(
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
      width: width ?? this.width,
      maxWidth: maxWidth ?? this.maxWidth,
      height: height ?? this.height,
      maxHeight: maxHeight ?? this.maxHeight,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      barrierDismissible: barrierDismissible ?? this.barrierDismissible,
      showCloseButton: showCloseButton ?? this.showCloseButton,
      barrierOpacity: barrierOpacity ?? this.barrierOpacity,
    );
  }

  // ===========================================================================
  // EFFECTIVE VALUES
  // ===========================================================================

  /// Blur effectivement appliqué au Modal.
  double get effectiveBlur => !enabled || !enableBlur ? 0.0 : blur;

  /// Opacité de fond effectivement appliquée.
  double get effectiveBackgroundOpacity => !enabled ? 0.0 : backgroundOpacity;

  /// Opacité de bordure effectivement appliquée.
  double get effectiveBorderOpacity =>
      !enabled || !enableBorder ? 0.0 : borderOpacity;

  /// Épaisseur de bordure effectivement appliquée.
  double get effectiveBorderWidth =>
      !enabled || !enableBorder ? 0.0 : borderWidth;

  /// Rayon effectivement appliqué au Modal.
  double get effectiveBorderRadius => !enabled ? 0.0 : borderRadius;

  /// Opacité d'ombre effectivement appliquée.
  double get effectiveShadowOpacity =>
      !enabled || !enableShadow ? 0.0 : shadowOpacity;

  /// Blur d'ombre effectivement appliqué.
  double get effectiveShadowBlur =>
      !enabled || !enableShadow ? 0.0 : shadowBlur;

  /// Décalage vertical de l'ombre effectivement appliqué.
  double get effectiveShadowOffsetY =>
      !enabled || !enableShadow ? 0.0 : shadowOffsetY;

  /// Largeur effective.
  double get effectiveWidth => !enabled ? 0.0 : width;

  /// Largeur maximale effective.
  double get effectiveMaxWidth => !enabled ? 0.0 : maxWidth;

  /// Hauteur effective.
  double get effectiveHeight => !enabled ? 0.0 : height;

  /// Hauteur maximale effective.
  double get effectiveMaxHeight => !enabled ? 0.0 : maxHeight;

  /// Padding horizontal effectif.
  double get effectiveHorizontalPadding => !enabled ? 0.0 : horizontalPadding;

  /// Padding vertical effectif.
  double get effectiveVerticalPadding => !enabled ? 0.0 : verticalPadding;

  /// Opacité effective de la barrière.
  double get effectiveBarrierOpacity => !enabled ? 0.0 : barrierOpacity;

  // ===========================================================================
  // JSON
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
      'width': width,
      'maxWidth': maxWidth,
      'height': height,
      'maxHeight': maxHeight,
      'horizontalPadding': horizontalPadding,
      'verticalPadding': verticalPadding,
      'barrierDismissible': barrierDismissible,
      'showCloseButton': showCloseButton,
      'barrierOpacity': barrierOpacity,
    };
  }

  factory AppearanceModalSettings.fromJson(Map<String, dynamic> json) {
    return AppearanceModalSettings(
      enabled: _readBool(json, 'enabled', AppConstants.modalDefaultEnabled),
      enableBlur: _readBool(
        json,
        'enableBlur',
        AppConstants.modalDefaultEnableBlur,
      ),
      blur: _readDouble(json, 'blur', AppConstants.modalDefaultBlur),
      backgroundOpacity: _readDouble(
        json,
        'backgroundOpacity',
        AppConstants.modalDefaultBackgroundOpacity,
      ),
      enableBorder: _readBool(
        json,
        'enableBorder',
        AppConstants.modalDefaultEnableBorder,
      ),
      borderOpacity: _readDouble(
        json,
        'borderOpacity',
        AppConstants.modalDefaultBorderOpacity,
      ),
      borderWidth: _readDouble(
        json,
        'borderWidth',
        AppConstants.modalDefaultBorderWidth,
      ),
      borderRadius: _readDouble(
        json,
        'borderRadius',
        AppConstants.modalDefaultBorderRadius,
      ),
      enableShadow: _readBool(
        json,
        'enableShadow',
        AppConstants.modalDefaultEnableShadow,
      ),
      shadowOpacity: _readDouble(
        json,
        'shadowOpacity',
        AppConstants.modalDefaultShadowOpacity,
      ),
      shadowBlur: _readDouble(
        json,
        'shadowBlur',
        AppConstants.modalDefaultShadowBlur,
      ),
      shadowOffsetY: _readDouble(
        json,
        'shadowOffsetY',
        AppConstants.modalDefaultShadowOffsetY,
      ),
      width: _readDouble(json, 'width', AppConstants.modalDefaultWidth),
      maxWidth: _readDouble(
        json,
        'maxWidth',
        AppConstants.modalDefaultMaxWidth,
      ),
      height: _readDouble(json, 'height', AppConstants.modalDefaultHeight),
      maxHeight: _readDouble(
        json,
        'maxHeight',
        AppConstants.modalDefaultMaxHeight,
      ),
      horizontalPadding: _readDouble(
        json,
        'horizontalPadding',
        AppConstants.modalDefaultHorizontalPadding,
      ),
      verticalPadding: _readDouble(
        json,
        'verticalPadding',
        AppConstants.modalDefaultVerticalPadding,
      ),
      barrierDismissible: _readBool(
        json,
        'barrierDismissible',
        AppConstants.modalDefaultBarrierDismissible,
      ),
      showCloseButton: _readBool(
        json,
        'showCloseButton',
        AppConstants.modalDefaultShowCloseButton,
      ),
      barrierOpacity: _readDouble(
        json,
        'barrierOpacity',
        AppConstants.modalDefaultBarrierOpacity,
      ),
    );
  }

  // ===========================================================================
  // JSON HELPERS
  // ===========================================================================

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
