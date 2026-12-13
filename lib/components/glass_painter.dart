import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../enums/glass_enums.dart';
import '../theme/glass_effects.dart';

class GlassPainter extends CustomPainter {
  final GlassEffects effects;
  final GlassShapeType shapeType;
  final bool useAquaReflect;
  final double customRadius;

  GlassPainter({
    required this.effects,
    required this.shapeType,
    required this.useAquaReflect,
    required this.customRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // ==========================================================
    // FORME - FIX BORDURE: respecte customRadius même en pill
    // comme GlassInputStyle le fait pour les inputs
    // ==========================================================
    late Path shapePath;

    switch (shapeType) {
      case GlassShapeType.circle:
        final double diameter = math.min(size.width, size.height);
        final double left = (size.width - diameter) / 2;
        final double top = (size.height - diameter) / 2;
        shapePath = Path()..addOval(Rect.fromLTWH(left, top, diameter, diameter));
        break;

      case GlassShapeType.squareRounded:
        final double maxRadius = math.min(size.width, size.height) / 2;
        final double safeRadius = customRadius.clamp(0.0, maxRadius);
        shapePath = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(safeRadius)));
        break;

      case GlassShapeType.capsuleVertical:
        final double radius = customRadius > 0 ? customRadius : size.width / 2;
        shapePath = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
        break;

      case GlassShapeType.pillHorizontal:
      case GlassShapeType.pill:
      case GlassShapeType.stadium:
        // FIX: avant tu forçais height/2, maintenant tu respectes le slider borderRadius
        // comme pour GlassInputStyle.borderRadius
        final double radius = customRadius > 0 ? customRadius : size.height / 2;
        shapePath = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
        break;
    }

    // ==========================================================
    // 1. OMBRE - utilise effects comme GlassInputStyle
    // ==========================================================
    if (effects.enableShadow) {
      final Paint shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: effects.shadowOpacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, effects.shadowBlur);

      canvas.drawPath(shapePath.shift(Offset(0, effects.shadowOffsetY)), shadowPaint);
    }

    // ==========================================================
    // 2. FOND GLASS - bgGradient vient déjà de effectiveBackgroundOpacity
    // ==========================================================
    final Paint bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: effects.bgGradient,
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(shapePath, bgPaint);

    // ==========================================================
    // 3. REFLET AQUA
    // ==========================================================
    if (useAquaReflect) {
      canvas.save();
      canvas.clipPath(shapePath);

      final Rect reflectionRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.60);

      final Paint reflectionPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.10 * effects.surfaceOpacity),
            Colors.white.withValues(alpha: 0.035 * effects.surfaceOpacity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.25, 0.60],
        ).createShader(reflectionRect);

      canvas.drawRect(reflectionRect, reflectionPaint);
      canvas.restore();
    }

    // ==========================================================
    // 4. CONTOUR - utilise borderOpacity et borderWidth comme GlassInputStyle
    // ==========================================================
    if (effects.enableBorder) {
      final List<Color> borderColors = effects.borderGradient.isEmpty
          ? [
              Colors.white.withValues(alpha: effects.borderOpacity),
              Colors.white.withValues(alpha: effects.borderOpacity * 0.3),
              Colors.white.withValues(alpha: effects.borderOpacity * 0.6),
            ]
          : effects.borderGradient.map((c) => c.withValues(alpha: effects.borderOpacity)).toList();

      final Paint borderPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: borderColors,
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = effects.borderWidth;

      canvas.drawPath(shapePath, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant GlassPainter oldDelegate) {
    return oldDelegate.effects != effects ||
        oldDelegate.shapeType != shapeType ||
        oldDelegate.useAquaReflect != useAquaReflect ||
        oldDelegate.customRadius != customRadius;
  }
}