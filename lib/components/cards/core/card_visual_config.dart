
import 'package:flutter/material.dart';

/// ============================================================================
/// CARD VISUAL CONFIG
/// ============================================================================
///
/// Configuration visuelle réutilisable pour les éléments de GenericCard.
///
/// Permet de personnaliser les textes, icônes, couleurs, polices et dimensions
/// sans modifier le moteur de rendu de la carte.
///
/// Exemple :
///
/// ```dart
/// const CardVisualConfig(
///   label: 'À VENDRE',
///   icon: Icons.sell_outlined,
///   backgroundColor: Colors.green,
///   foregroundColor: Colors.white,
/// )
/// ```
@immutable
class CardVisualConfig {
  const CardVisualConfig({
    this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.fontFamily,
    this.fontSize,
    this.fontWeight,
    this.letterSpacing,
    this.borderRadius,
    this.padding,
    this.iconSize,
    this.maxWidth,
    this.boxShadow,
  });

  /// Texte affiché.
  final String? label;

  /// Icône affichée.
  final IconData? icon;

  /// Couleur de fond.
  final Color? backgroundColor;

  /// Couleur du texte et de l'icône.
  final Color? foregroundColor;

  /// Couleur de bordure.
  final Color? borderColor;

  /// Famille de police.
  final String? fontFamily;

  /// Taille de police.
  final double? fontSize;

  /// Graisse de police.
  final FontWeight? fontWeight;

  /// Espacement entre les caractères.
  final double? letterSpacing;

  /// Rayon des coins.
  final double? borderRadius;

  /// Espacement intérieur.
  final EdgeInsetsGeometry? padding;

  /// Taille de l'icône.
  final double? iconSize;

  /// Largeur maximale.
  final double? maxWidth;

  /// Ombres personnalisées.
  final List<BoxShadow>? boxShadow;

  /// Retourne une copie avec les propriétés souhaitées modifiées.
  CardVisualConfig copyWith({
    String? label,
    IconData? icon,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    String? fontFamily,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? borderRadius,
    EdgeInsetsGeometry? padding,
    double? iconSize,
    double? maxWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return CardVisualConfig(
      label: label ?? this.label,
      icon: icon ?? this.icon,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      borderRadius: borderRadius ?? this.borderRadius,
      padding: padding ?? this.padding,
      iconSize: iconSize ?? this.iconSize,
      maxWidth: maxWidth ?? this.maxWidth,
      boxShadow: boxShadow ?? this.boxShadow,
    );
  }
}

