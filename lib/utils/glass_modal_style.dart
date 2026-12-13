import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

@immutable
class GlassModalStyle {
  // LAYOUT
  final double padding;
  final double spacing;
  final double borderRadius;
  final double? maxWidth;
  final double? maxHeight;
  final double headerHeight;
  final double footerHeight;

  // OFFSETS
  final double contentOffsetY;
  final double headerOffsetY;

  // SURFACE
  final double blur;
  final bool enableBlur;
  final double backgroundOpacity;

  // HEADER / FOOTER
  final Color? headerBackgroundColor;
  final Color? footerBackgroundColor;
  final double headerOpacity;
  final double footerOpacity;

  // BORDURE
  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;

  // OMBRE
  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;

  // SHAPE
  final GlassShapeType shape;

  const GlassModalStyle({
    this.padding = 24.0,
    this.spacing = 16.0,
    this.borderRadius = 28.0,
    this.maxWidth = 560.0,
    this.maxHeight,
    this.headerHeight = 64.0,
    this.footerHeight = 72.0,
    this.contentOffsetY = 0.0,
    this.headerOffsetY = 0.0,
    this.blur = 24.0,
    this.enableBlur = true,
    this.backgroundOpacity = 0.14,
    this.headerBackgroundColor,
    this.footerBackgroundColor,
    this.headerOpacity = 1.0,
    this.footerOpacity = 1.0,
    this.enableBorder = true,
    this.borderOpacity = 0.20,
    this.borderWidth = 1.0,
    this.enableShadow = true,
    this.shadowOpacity = 0.35,
    this.shadowBlur = 30.0,
    this.shadowOffsetY = 12.0,
    this.shape = GlassShapeType.squareRounded,
  });

  GlassModalStyle copyWith({
    double? padding, double? spacing, double? borderRadius,
    double? Function()? maxWidth, double? Function()? maxHeight,
    double? headerHeight, double? footerHeight,
    double? contentOffsetY, double? headerOffsetY,
    double? blur, bool? enableBlur, double? backgroundOpacity,
    Color? Function()? headerBackgroundColor, Color? Function()? footerBackgroundColor,
    double? headerOpacity, double? footerOpacity,
    bool? enableBorder, double? borderOpacity, double? borderWidth,
    bool? enableShadow, double? shadowOpacity, double? shadowBlur, double? shadowOffsetY,
    GlassShapeType? shape,
  }) {
    return GlassModalStyle(
      padding: padding?? this.padding,
      spacing: spacing?? this.spacing,
      borderRadius: borderRadius?? this.borderRadius,
      maxWidth: maxWidth!= null? maxWidth() : this.maxWidth,
      maxHeight: maxHeight!= null? maxHeight() : this.maxHeight,
      headerHeight: headerHeight?? this.headerHeight,
      footerHeight: footerHeight?? this.footerHeight,
      contentOffsetY: contentOffsetY?? this.contentOffsetY,
      headerOffsetY: headerOffsetY?? this.headerOffsetY,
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

  factory GlassModalStyle.compact() => const GlassModalStyle(padding: 16, spacing: 12, borderRadius: 20, maxWidth: 480);
  factory GlassModalStyle.dense() => const GlassModalStyle(padding: 12, spacing: 8, borderRadius: 16, maxWidth: 400);

  @override
  bool operator ==(Object other) => other is GlassModalStyle && other.padding == padding && other.borderRadius == borderRadius && other.blur == blur;
  @override
  int get hashCode => Object.hash(padding, borderRadius, blur);
}