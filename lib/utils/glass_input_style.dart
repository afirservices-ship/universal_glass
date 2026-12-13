import 'package:flutter/foundation.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS INPUT STYLE
/// ============================================================================
///
/// Valeurs de layout et de style neutres pour tous les inputs glass.
///
/// Ce modèle ne dépend d'aucun thème app. Il sert de pont entre ton app
/// et les composants du package.
///
/// Utilise-le avec [GlassInputStateStyle] pour gérer les états.
@immutable
class GlassInputStyle {
  // --------------------------------------------------------------------------
  // LAYOUT
  // --------------------------------------------------------------------------
  /// Hauteur totale du champ.
  final double fieldHeight;

  /// Padding horizontal interne.
  final double horizontalPadding;

  /// Padding vertical interne.
  final double verticalPadding;

  /// Rayon des coins.
  final double borderRadius;

  /// Taille de la police du texte saisi.
  final double fontSize;

  // --------------------------------------------------------------------------
  // OFFSETS - EXPOSÉS
  // --------------------------------------------------------------------------
  /// Décalage vertical fin du texte saisi (permet de corriger le centrage optique).
  final double textOffsetY;

  /// Décalage vertical fin du hint / placeholder.
  final double hintOffsetY;

  /// Décalage horizontal fin du texte et du hint.
  final double textOffsetX;

  // --------------------------------------------------------------------------
  // SURFACE GLASS
  // --------------------------------------------------------------------------
  /// Intensité du flou verre.
  final double blur;

  /// Active ou non le flou.
  final bool enableBlur;

  /// Opacité du fond verre.
  final double backgroundOpacity;

  // --------------------------------------------------------------------------
  // BORDURE
  // --------------------------------------------------------------------------
  /// Active ou non la bordure verre.
  final bool enableBorder;

  /// Opacité de la bordure.
  final double borderOpacity;

  /// Épaisseur de la bordure.
  final double borderWidth;

  // --------------------------------------------------------------------------
  // OMBRE
  // --------------------------------------------------------------------------
  /// Active ou non l'ombre portée.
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
  /// Si le champ est activé.
  final bool enabled;

  /// Active l'effet de survol / lift.
  final bool enableHover;

  /// Élévation au survol.
  final double hoverLift;

  // --------------------------------------------------------------------------
  // SHAPE
  // --------------------------------------------------------------------------
  /// Forme du conteneur (carré arrondi, cercle, etc.).
  final GlassShapeType shape;

  const GlassInputStyle({
    // LAYOUT
    this.fieldHeight = 58.0,
    this.horizontalPadding = 16.0,
    this.verticalPadding = 12.0,
    this.borderRadius = 16.0,
    this.fontSize = 16.0,
    // OFFSETS
    this.textOffsetY = 0.0,
    this.hintOffsetY = 0.0,
    this.textOffsetX = 0.0,
    // SURFACE
    this.blur = 20.0,
    this.enableBlur = true,
    this.backgroundOpacity = 0.12,
    // BORDURE
    this.enableBorder = true,
    this.borderOpacity = 0.20,
    this.borderWidth = 1.0,
    // OMBRE
    this.enableShadow = true,
    this.shadowOpacity = 0.30,
    this.shadowBlur = 10.0,
    this.shadowOffsetY = 4.0,
    // INTERACTION
    this.enabled = true,
    this.enableHover = true,
    this.hoverLift = 2.0,
    // SHAPE
    this.shape = GlassShapeType.squareRounded,
  });

  /// Crée une copie avec les champs modifiés
  GlassInputStyle copyWith({
    double? fieldHeight,
    double? horizontalPadding,
    double? verticalPadding,
    double? borderRadius,
    double? fontSize,
    double? textOffsetY,
    double? hintOffsetY,
    double? textOffsetX,
    double? blur,
    bool? enableBlur,
    double? backgroundOpacity,
    bool? enableBorder,
    double? borderOpacity,
    double? borderWidth,
    bool? enableShadow,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetY,
    bool? enabled,
    bool? enableHover,
    double? hoverLift,
    GlassShapeType? shape,
  }) {
    return GlassInputStyle(
      fieldHeight: fieldHeight ?? this.fieldHeight,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      borderRadius: borderRadius ?? this.borderRadius,
      fontSize: fontSize ?? this.fontSize,
      textOffsetY: textOffsetY ?? this.textOffsetY,
      hintOffsetY: hintOffsetY ?? this.hintOffsetY,
      textOffsetX: textOffsetX ?? this.textOffsetX,
      blur: blur ?? this.blur,
      enableBlur: enableBlur ?? this.enableBlur,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      enableBorder: enableBorder ?? this.enableBorder,
      borderOpacity: borderOpacity ?? this.borderOpacity,
      borderWidth: borderWidth ?? this.borderWidth,
      enableShadow: enableShadow ?? this.enableShadow,
      shadowOpacity: shadowOpacity ?? this.shadowOpacity,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      enabled: enabled ?? this.enabled,
      enableHover: enableHover ?? this.enableHover,
      hoverLift: hoverLift ?? this.hoverLift,
      shape: shape ?? this.shape,
    );
  }

  /// Style par défaut compact pour mobile
  factory GlassInputStyle.compact() {
    return const GlassInputStyle(
      fieldHeight: 48.0,
      horizontalPadding: 12.0,
      verticalPadding: 10.0,
      borderRadius: 12.0,
      fontSize: 14.0,
    );
  }

  /// Style par défaut dense
  factory GlassInputStyle.dense() {
    return const GlassInputStyle(
      fieldHeight: 40.0,
      horizontalPadding: 12.0,
      verticalPadding: 8.0,
      borderRadius: 10.0,
      fontSize: 13.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GlassInputStyle &&
        other.fieldHeight == fieldHeight &&
        other.horizontalPadding == horizontalPadding &&
        other.verticalPadding == verticalPadding &&
        other.borderRadius == borderRadius &&
        other.fontSize == fontSize &&
        other.textOffsetY == textOffsetY &&
        other.hintOffsetY == hintOffsetY &&
        other.textOffsetX == textOffsetX &&
        other.blur == blur &&
        other.enableBlur == enableBlur &&
        other.backgroundOpacity == backgroundOpacity &&
        other.enableBorder == enableBorder &&
        other.borderOpacity == borderOpacity &&
        other.borderWidth == borderWidth &&
        other.enableShadow == enableShadow &&
        other.shadowOpacity == shadowOpacity &&
        other.shadowBlur == shadowBlur &&
        other.shadowOffsetY == shadowOffsetY &&
        other.enabled == enabled &&
        other.enableHover == enableHover &&
        other.hoverLift == hoverLift &&
        other.shape == shape;
  }

  @override
  int get hashCode => Object.hashAll([
    fieldHeight,
    horizontalPadding,
    verticalPadding,
    borderRadius,
    fontSize,
    textOffsetY,
    hintOffsetY,
    textOffsetX,
    blur,
    enableBlur,
    backgroundOpacity,
    enableBorder,
    borderOpacity,
    borderWidth,
    enableShadow,
    shadowOpacity,
    shadowBlur,
    shadowOffsetY,
    enabled,
    enableHover,
    hoverLift,
    shape,
  ]);

  @override
  String toString() {
    return 'GlassInputStyle(fieldHeight: $fieldHeight, fontSize: $fontSize, textOffsetY: $textOffsetY, hintOffsetY: $hintOffsetY, textOffsetX: $textOffsetX, borderRadius: $borderRadius, shape: $shape, enabled: $enabled)';
  }
}
