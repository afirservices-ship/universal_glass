import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

@immutable
class GlassDialogStyle {
  // LAYOUT
  final double padding;
  final double spacing;
  final double borderRadius;
  final double? maxWidth;
  final double titleSpacing;
  final double contentSpacing;

  // OFFSETS
  final double contentOffsetY;
  final double titleOffsetY;

  // SURFACE
  final double blur;
  final bool enableBlur;
  final double backgroundOpacity;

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

  const GlassDialogStyle({
    this.padding = 24.0,
    this.spacing = 16.0,
    this.borderRadius = 24.0,
    this.maxWidth = 420.0,
    this.titleSpacing = 8.0,
    this.contentSpacing = 16.0,
    this.contentOffsetY = 0.0,
    this.titleOffsetY = 0.0,
    this.blur = 22.0,
    this.enableBlur = true,
    this.backgroundOpacity = 0.16,
    this.enableBorder = true,
    this.borderOpacity = 0.20,
    this.borderWidth = 1.0,
    this.enableShadow = true,
    this.shadowOpacity = 0.35,
    this.shadowBlur = 24.0,
    this.shadowOffsetY = 10.0,
    this.shape = GlassShapeType.squareRounded,
  });

  GlassDialogStyle copyWith({
    double? padding, double? spacing, double? borderRadius,
    double? Function()? maxWidth, double? titleSpacing, double? contentSpacing,
    double? contentOffsetY, double? titleOffsetY,
    double? blur, bool? enableBlur, double? backgroundOpacity,
    bool? enableBorder, double? borderOpacity, double? borderWidth,
    bool? enableShadow, double? shadowOpacity, double? shadowBlur, double? shadowOffsetY,
    GlassShapeType? shape,
  }) {
    return GlassDialogStyle(
      padding: padding?? this.padding,
      spacing: spacing?? this.spacing,
      borderRadius: borderRadius?? this.borderRadius,
      maxWidth: maxWidth!= null? maxWidth() : this.maxWidth,
      titleSpacing: titleSpacing?? this.titleSpacing,
      contentSpacing: contentSpacing?? this.contentSpacing,
      contentOffsetY: contentOffsetY?? this.contentOffsetY,
      titleOffsetY: titleOffsetY?? this.titleOffsetY,
      blur: blur?? this.blur,
      enableBlur: enableBlur?? this.enableBlur,
      backgroundOpacity: backgroundOpacity?? this.backgroundOpacity,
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

  factory GlassDialogStyle.compact() => const GlassDialogStyle(padding: 16, spacing: 12, borderRadius: 18, maxWidth: 360);
  factory GlassDialogStyle.dense() => const GlassDialogStyle(padding: 12, spacing: 8, borderRadius: 14, maxWidth: 320);
}