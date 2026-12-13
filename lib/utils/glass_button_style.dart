import 'package:flutter/material.dart';
import '../enums/glass_enums.dart';

@immutable
class GlassButtonStyle {
  final double height;
  final double? width;
  final double horizontalPadding;
  final double verticalPadding;
  final double borderRadius;
  final double fontSize;
  final double leadingIconScale;
  final double bubbleRatio;
  final double iconRatio;
  final double blur;
  final bool enableBlur;
  final double backgroundOpacity;
  final bool enableBorder;
  final double borderOpacity;
  final double borderWidth;
  final bool enableShadow;
  final double shadowOpacity;
  final double shadowBlur;
  final double shadowOffsetY;
  final bool enabled;
  final bool enableHover;
  final double hoverLift;
  final GlassShapeType shape;
  final Color? backgroundColor; // <- FIX TON ERREUR

  const GlassButtonStyle({
    this.height = 50.0,
    this.width,
    this.horizontalPadding = 12.0,
    this.verticalPadding = 0.0,
    this.borderRadius = 35.0,
    this.fontSize = 16.0,
    this.leadingIconScale = 60.0,
    this.bubbleRatio = 0.60,
    this.iconRatio = 0.66,
    this.blur = 20.0,
    this.enableBlur = true,
    this.backgroundOpacity = 0.12,
    this.enableBorder = true,
    this.borderOpacity = 0.20,
    this.borderWidth = 1.0,
    this.enableShadow = true,
    this.shadowOpacity = 0.30,
    this.shadowBlur = 10.0,
    this.shadowOffsetY = 4.0,
    this.enabled = true,
    this.enableHover = true,
    this.hoverLift = 2.0,
    this.shape = GlassShapeType.pill,
    this.backgroundColor,
  });

  GlassButtonStyle copyWith({
    double? height, double? width, double? horizontalPadding, double? verticalPadding,
    double? borderRadius, double? fontSize, double? leadingIconScale, double? bubbleRatio,
    double? iconRatio, double? blur, bool? enableBlur, double? backgroundOpacity,
    bool? enableBorder, double? borderOpacity, double? borderWidth, bool? enableShadow,
    double? shadowOpacity, double? shadowBlur, double? shadowOffsetY, bool? enabled,
    bool? enableHover, double? hoverLift, GlassShapeType? shape, Color? backgroundColor,
  }) {
    return GlassButtonStyle(
      height: height ?? this.height,
      width: width ?? this.width,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      borderRadius: borderRadius ?? this.borderRadius,
      fontSize: fontSize ?? this.fontSize,
      leadingIconScale: leadingIconScale ?? this.leadingIconScale,
      bubbleRatio: bubbleRatio ?? this.bubbleRatio,
      iconRatio: iconRatio ?? this.iconRatio,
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
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  factory GlassButtonStyle.compact() => const GlassButtonStyle(height: 40.0, borderRadius: 12.0, fontSize: 14.0);

  @override
  bool operator ==(Object other) => other is GlassButtonStyle && other.backgroundColor == backgroundColor && other.height == height;
  @override
  int get hashCode => Object.hashAll([height, width, borderRadius, backgroundColor, shape]);
}