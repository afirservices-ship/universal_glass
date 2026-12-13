import 'package:flutter/foundation.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// APPEARANCE BUTTON SETTINGS
/// ============================================================================
///
/// Réglages d'apparence pour les boutons Glass.
///
/// Stocke les valeurs brutes + expose les `effective*` qui tiennent compte
/// de `enabled` et des différents toggles.
///
/// Utilisé par [AfirButton] pour configurer [GlassButton] sans dupliquer
/// la logique de rendu du composant Glass.
@immutable
class AppearanceButtonSettings {
  // --------------------------------------------------------------------------
  // GLOBAL
  // --------------------------------------------------------------------------

  /// Si le bouton est activé.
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

  /// Active la bordure.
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

  /// Active l'effet hover.
  final bool enableHover;

  /// Élévation au hover.
  final double hoverLift;

  /// Active le glow du bouton.
  final bool enableGlow;

  /// Opacité du glow.
  final double glowOpacity;

  // --------------------------------------------------------------------------
  // LAYOUT
  // --------------------------------------------------------------------------

  /// Hauteur du bouton.
  final double height;

  /// Largeur par défaut du bouton.
  final double width;

  /// Taille de la police.
  final double fontSize;

  /// Échelle de l'icône principale.
  final double leadingIconScale;

  /// Espace entre l'icône et le texte.
  final double iconSpacing;

  // --------------------------------------------------------------------------
  // ICON / BUBBLE
  // --------------------------------------------------------------------------

  /// Active la bulle autour de l'icône.
  final bool useIconBubble;

  /// Ratio de la bulle de l'icône.
  final double bubbleRatio;

  /// Ratio de l'icône dans sa bulle.
  final double iconRatio;

  /// Active la coloration de l'icône selon le thème.
  final bool useTintedIcon;

  // --------------------------------------------------------------------------
  // EFFECTIVE
  // --------------------------------------------------------------------------

  const AppearanceButtonSettings({
    this.enabled = AppConstants.buttonDefaultEnabled,
    this.enableBlur = AppConstants.buttonDefaultEnableBlur,
    this.blur = AppConstants.buttonDefaultBlur,
    this.backgroundOpacity = AppConstants.buttonDefaultBackgroundOpacity,
    this.enableBorder = AppConstants.buttonDefaultEnableBorder,
    this.borderOpacity = AppConstants.buttonDefaultBorderOpacity,
    this.borderWidth = AppConstants.buttonDefaultBorderWidth,
    this.borderRadius = AppConstants.buttonDefaultBorderRadius,
    this.enableShadow = AppConstants.buttonDefaultEnableShadow,
    this.shadowOpacity = AppConstants.buttonDefaultShadowOpacity,
    this.shadowBlur = AppConstants.buttonDefaultShadowBlur,
    this.shadowOffsetY = AppConstants.buttonDefaultShadowOffsetY,
    this.enableHover = AppConstants.buttonDefaultEnableHover,
    this.hoverLift = AppConstants.buttonDefaultHoverLift,
    this.enableGlow = AppConstants.buttonDefaultEnableGlow,
    this.glowOpacity = AppConstants.buttonDefaultGlowOpacity,
    this.height = AppConstants.buttonDefaultHeight,
    this.width = AppConstants.buttonDefaultWidth,
    this.fontSize = AppConstants.buttonDefaultFontSize,
    this.leadingIconScale = AppConstants.buttonDefaultLeadingIconScale,
    this.iconSpacing = AppConstants.buttonDefaultIconSpacing,
    this.useIconBubble = AppConstants.buttonDefaultUseIconBubble,
    this.bubbleRatio = AppConstants.buttonDefaultBubbleRatio,
    this.iconRatio = AppConstants.buttonDefaultIconRatio,
    this.useTintedIcon = AppConstants.buttonDefaultUseTintedIcon,
  });

  /// Crée une copie avec les champs modifiés.
  AppearanceButtonSettings copyWith({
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
    bool? enableGlow,
    double? glowOpacity,
    double? height,
    double? width,
    double? fontSize,
    double? leadingIconScale,
    double? iconSpacing,
    bool? useIconBubble,
    double? bubbleRatio,
    double? iconRatio,
    bool? useTintedIcon,
  }) {
    return AppearanceButtonSettings(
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
      enableHover: enableHover?? this.enableHover,
      hoverLift: hoverLift?? this.hoverLift,
      enableGlow: enableGlow?? this.enableGlow,
      glowOpacity: glowOpacity?? this.glowOpacity,
      height: height?? this.height,
      width: width?? this.width,
      fontSize: fontSize?? this.fontSize,
      leadingIconScale: leadingIconScale?? this.leadingIconScale,
      iconSpacing: iconSpacing?? this.iconSpacing,
      useIconBubble: useIconBubble?? this.useIconBubble,
      bubbleRatio: bubbleRatio?? this.bubbleRatio,
      iconRatio: iconRatio?? this.iconRatio,
      useTintedIcon: useTintedIcon?? this.useTintedIcon,
    );
  }

  // ========================================================================
  // EFFECTIVE
  // ========================================================================

  /// Flou effectif.
  /// Désactivé si le bouton est disabled ou si le toggle blur est off.
  double get effectiveBlur =>!enabled ||!enableBlur? 0.0 : blur;

  /// Opacité effective du fond.
  /// FIX: ne passe plus à 0.0 quand disabled sinon on voit le gradient noir
  /// de la HomeImageCard à travers et on a l'impression de 2 boutons superposés.
  double get effectiveBackgroundOpacity =>!enabled? 0.35 : backgroundOpacity;

  /// Opacité effective de la bordure.
  double get effectiveBorderOpacity =>!enabled ||!enableBorder? 0.0 : borderOpacity;

  /// Épaisseur effective de la bordure.
  double get effectiveBorderWidth =>!enabled ||!enableBorder? 0.0 : borderWidth;

  /// Rayon effectif.
  /// FIX: le radius doit rester même disabled, sinon le SizedBox parent garde
  /// le radius arrondi et le bouton interne passe carré = effet double.
  double get effectiveBorderRadius => borderRadius;

  /// Opacité effective de l'ombre.
  double get effectiveShadowOpacity =>!enabled ||!enableShadow? 0.0 : shadowOpacity;

  /// Flou effectif de l'ombre.
  double get effectiveShadowBlur =>!enabled ||!enableShadow? 0.0 : shadowBlur;

  /// Décalage vertical effectif de l'ombre.
  double get effectiveShadowOffsetY =>!enabled ||!enableShadow? 0.0 : shadowOffsetY;

  /// Élévation effective au hover.
  double get effectiveHoverLift =>!enabled ||!enableHover? 0.0 : hoverLift;

  /// Opacité effective du glow.
  double get effectiveGlowOpacity =>!enabled ||!enableGlow? 0.0 : glowOpacity;

  /// Hauteur effective.
  /// FIX: garde la hauteur même disabled pour ne pas collapser dans le carousel.
  double get effectiveHeight => height;

  /// Largeur effective.
  /// FIX: ne passe plus à 0.0 sinon le SizedBox externe (150) reste et le bouton interne disparaît.
  double get effectiveWidth => width;

  /// Taille effective de la police.
  /// FIX: ne passe plus à 0.0 sinon texte invisible mais container noir toujours visible.
  double get effectiveFontSize => fontSize;

  /// Échelle effective de l'icône.
  double get effectiveLeadingIconScale => leadingIconScale;

  /// Espacement effectif entre l'icône et le texte.
  double get effectiveIconSpacing => iconSpacing;

  /// Active effectivement la bulle d'icône.
  bool get effectiveUseIconBubble => useIconBubble;

  /// Ratio effectif de la bulle.
  double get effectiveBubbleRatio => bubbleRatio;

  /// Ratio effectif de l'icône.
  double get effectiveIconRatio => iconRatio;

  /// Active effectivement la coloration de l'icône.
  bool get effectiveUseTintedIcon => useTintedIcon;

  // ========================================================================
  // SERIALIZATION
  // ========================================================================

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
      'enableGlow': enableGlow,
      'glowOpacity': glowOpacity,
      'height': height,
      'width': width,
      'fontSize': fontSize,
      'leadingIconScale': leadingIconScale,
      'iconSpacing': iconSpacing,
      'useIconBubble': useIconBubble,
      'bubbleRatio': bubbleRatio,
      'iconRatio': iconRatio,
      'useTintedIcon': useTintedIcon,
    };
  }

  factory AppearanceButtonSettings.fromJson(Map<String, dynamic> json) {
    return AppearanceButtonSettings(
      enabled: _readBool(json, 'enabled', AppConstants.buttonDefaultEnabled),
      enableBlur: _readBool(json, 'enableBlur', AppConstants.buttonDefaultEnableBlur),
      blur: _readDouble(json, 'blur', AppConstants.buttonDefaultBlur),
      backgroundOpacity: _readDouble(json, 'backgroundOpacity', AppConstants.buttonDefaultBackgroundOpacity),
      enableBorder: _readBool(json, 'enableBorder', AppConstants.buttonDefaultEnableBorder),
      borderOpacity: _readDouble(json, 'borderOpacity', AppConstants.buttonDefaultBorderOpacity),
      borderWidth: _readDouble(json, 'borderWidth', AppConstants.buttonDefaultBorderWidth),
      borderRadius: _readDouble(json, 'borderRadius', AppConstants.buttonDefaultBorderRadius),
      enableShadow: _readBool(json, 'enableShadow', AppConstants.buttonDefaultEnableShadow),
      shadowOpacity: _readDouble(json, 'shadowOpacity', AppConstants.buttonDefaultShadowOpacity),
      shadowBlur: _readDouble(json, 'shadowBlur', AppConstants.buttonDefaultShadowBlur),
      shadowOffsetY: _readDouble(json, 'shadowOffsetY', AppConstants.buttonDefaultShadowOffsetY),
      enableHover: _readBool(json, 'enableHover', AppConstants.buttonDefaultEnableHover),
      hoverLift: _readDouble(json, 'hoverLift', AppConstants.buttonDefaultHoverLift),
      enableGlow: _readBool(json, 'enableGlow', AppConstants.buttonDefaultEnableGlow),
      glowOpacity: _readDouble(json, 'glowOpacity', AppConstants.buttonDefaultGlowOpacity),
      height: _readDouble(json, 'height', AppConstants.buttonDefaultHeight),
      width: _readDouble(json, 'width', AppConstants.buttonDefaultWidth),
      fontSize: _readDouble(json, 'fontSize', AppConstants.buttonDefaultFontSize),
      leadingIconScale: _readDouble(json, 'leadingIconScale', AppConstants.buttonDefaultLeadingIconScale),
      iconSpacing: _readDouble(json, 'iconSpacing', AppConstants.buttonDefaultIconSpacing),
      useIconBubble: _readBool(json, 'useIconBubble', AppConstants.buttonDefaultUseIconBubble),
      bubbleRatio: _readDouble(json, 'bubbleRatio', AppConstants.buttonDefaultBubbleRatio),
      iconRatio: _readDouble(json, 'iconRatio', AppConstants.buttonDefaultIconRatio),
      useTintedIcon: _readBool(json, 'useTintedIcon', AppConstants.buttonDefaultUseTintedIcon),
    );
  }

  // ========================================================================
  // JSON HELPERS
  // ========================================================================

  static bool _readBool(Map<String, dynamic> json, String key, bool fallback) {
    final dynamic value = json[key];
    return value is bool? value : fallback;
  }

  static double _readDouble(Map<String, dynamic> json, String key, double fallback) {
    final dynamic value = json[key];
    return value is num? value.toDouble() : fallback;
  }
}