import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS FORM STYLE
/// ============================================================================
///
/// Valeurs de layout et de style neutres pour GlassForm.
///
/// Même architecture que [GlassInputStyle].
@immutable
class GlassFormStyle {
  // --------------------------------------------------------------------------
  // LAYOUT
  // --------------------------------------------------------------------------
  final double padding;
  final double spacing;
  final double borderRadius;
  final double? maxHeight;
  final double headerHeight;
  final double footerHeight;

  // --------------------------------------------------------------------------
  // OFFSETS - EXPOSÉS
  // --------------------------------------------------------------------------
  final double contentOffsetY;
  final double headerOffsetY;
  final double footerOffsetY;

  // --------------------------------------------------------------------------
  // SURFACE GLASS
  // --------------------------------------------------------------------------
  final double blur;
  final bool enableBlur;
  final double backgroundOpacity;

  // --------------------------------------------------------------------------
  // HEADER / FOOTER
  // --------------------------------------------------------------------------
  final Color? headerBackgroundColor;
  final Color? footerBackgroundColor;
  final double headerOpacity;
  final double footerOpacity;

  // --------------------------------------------------------------------------
  // BORDURE
  // --------------------------------------------------------------------------
  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;

  // --------------------------------------------------------------------------
  // OMBRE
  // --------------------------------------------------------------------------
  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;

  // --------------------------------------------------------------------------
  // SHAPE
  // --------------------------------------------------------------------------
  final GlassShapeType shape;

  const GlassFormStyle({
    // LAYOUT
    this.padding = 24.0,
    this.spacing = 16.0,
    this.borderRadius = 24.0,
    this.maxHeight,
    this.headerHeight = 65.0,
    this.footerHeight = 60.0,
    // OFFSETS
    this.contentOffsetY = 0.0,
    this.headerOffsetY = 0.0,
    this.footerOffsetY = 0.0,
    // SURFACE
    this.blur = 20.0,
    this.enableBlur = true,
    this.backgroundOpacity = 0.12,
    // HEADER / FOOTER
    this.headerBackgroundColor,
    this.footerBackgroundColor,
    this.headerOpacity = 1.0,
    this.footerOpacity = 1.0,
    // BORDURE
    this.enableBorder = true,
    this.borderOpacity = 0.20,
    this.borderWidth = 1.0,
    // OMBRE
    this.enableShadow = true,
    this.shadowOpacity = 0.30,
    this.shadowBlur = 20.0,
    this.shadowOffsetY = 8.0,
    // SHAPE
    this.shape = GlassShapeType.squareRounded,
  });

  GlassFormStyle copyWith({
    double? padding,
    double? spacing,
    double? borderRadius,
    double? Function()? maxHeight,
    double? headerHeight,
    double? footerHeight,
    double? contentOffsetY,
    double? headerOffsetY,
    double? footerOffsetY,
    double? blur,
    bool? enableBlur,
    double? backgroundOpacity,
    Color? Function()? headerBackgroundColor,
    Color? Function()? footerBackgroundColor,
    double? headerOpacity,
    double? footerOpacity,
    bool? enableBorder,
    double? borderOpacity,
    double? borderWidth,
    bool? enableShadow,
    double? shadowOpacity,
    double? shadowBlur,
    double? shadowOffsetY,
    GlassShapeType? shape,
  }) {
    return GlassFormStyle(
      padding: padding?? this.padding,
      spacing: spacing?? this.spacing,
      borderRadius: borderRadius?? this.borderRadius,
      maxHeight: maxHeight!= null? maxHeight() : this.maxHeight,
      headerHeight: headerHeight?? this.headerHeight,
      footerHeight: footerHeight?? this.footerHeight,
      contentOffsetY: contentOffsetY?? this.contentOffsetY,
      headerOffsetY: headerOffsetY?? this.headerOffsetY,
      footerOffsetY: footerOffsetY?? this.footerOffsetY,
      blur: blur?? this.blur,
      enableBlur: enableBlur?? this.enableBlur,
      backgroundOpacity: backgroundOpacity?? this.backgroundOpacity,
      headerBackgroundColor: headerBackgroundColor!= null? headerBackgroundColor() : this.headerBackgroundColor,
      footerBackgroundColor: footerBackgroundColor!= null? footerBackgroundColor() : this.footerBackgroundColor,
      headerOpacity: headerOpacity?? this.headerOpacity,
      footerOpacity: footerOpacity?? this.footerOpacity,
      enableBorder: enableBorder?? this.enableBorder,
      borderOpacity: borderOpacity?? this.borderOpacity,
      borderWidth: borderWidth?? this.borderWidth,
      enableShadow: enableShadow?? this.enableShadow,
      shadowOpacity: shadowOpacity?? this.shadowOpacity,
      shadowBlur: shadowBlur?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY?? this.shadowOffsetY,
      shape: shape?? this.shape,
    );
  }

  factory GlassFormStyle.compact() {
    return const GlassFormStyle(
      padding: 16.0,
      spacing: 12.0,
      borderRadius: 16.0,
      headerHeight: 56.0,
      footerHeight: 64.0,
    );
  }

  factory GlassFormStyle.dense() {
    return const GlassFormStyle(
      padding: 12.0,
      spacing: 8.0,
      borderRadius: 12.0,
      headerHeight: 48.0,
      footerHeight: 56.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GlassFormStyle &&
        other.padding == padding &&
        other.spacing == spacing &&
        other.borderRadius == borderRadius &&
        other.maxHeight == maxHeight &&
        other.headerHeight == headerHeight &&
        other.footerHeight == footerHeight &&
        other.contentOffsetY == contentOffsetY &&
        other.headerOffsetY == headerOffsetY &&
        other.footerOffsetY == footerOffsetY &&
        other.blur == blur &&
        other.enableBlur == enableBlur &&
        other.backgroundOpacity == backgroundOpacity &&
        other.headerBackgroundColor == headerBackgroundColor &&
        other.footerBackgroundColor == footerBackgroundColor &&
        other.headerOpacity == headerOpacity &&
        other.footerOpacity == footerOpacity &&
        other.enableBorder == enableBorder &&
        other.borderOpacity == borderOpacity &&
        other.borderWidth == borderWidth &&
        other.enableShadow == enableShadow &&
        other.shadowOpacity == shadowOpacity &&
        other.shadowBlur == shadowBlur &&
        other.shadowOffsetY == shadowOffsetY &&
        other.shape == shape;
  }

  @override
  int get hashCode => Object.hashAll([
    padding,
    spacing,
    borderRadius,
    maxHeight,
    headerHeight,
    footerHeight,
    contentOffsetY,
    headerOffsetY,
    footerOffsetY,
    blur,
    enableBlur,
    backgroundOpacity,
    headerBackgroundColor,
    footerBackgroundColor,
    headerOpacity,
    footerOpacity,
    enableBorder,
    borderOpacity,
    borderWidth,
    enableShadow,
    shadowOpacity,
    shadowBlur,
    shadowOffsetY,
    shape,
  ]);

  @override
  String toString() {
    return 'GlassFormStyle(padding: $padding, spacing: $spacing, borderRadius: $borderRadius, headerHeight: $headerHeight, footerHeight: $footerHeight, shape: $shape)';
  }
}