import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';


/// Icône animée utilisée par [GlassWelcomeCard].
///
/// L'animation combine :
/// - légère respiration ;
/// - légère rotation ;
/// - halo dynamique ;
/// - relief convexe via GlassControlTransform.
///
/// Seule la bulle de l'icône reçoit la transformation.
/// La surface principale reste gérée par GlassWelcomeCard.
class GlassWelcomeIcon extends StatelessWidget {
  const GlassWelcomeIcon({
    super.key,
    required this.glass,
    required this.icon,
    required this.accent,
    required this.scale,
    required this.rotation,
    required this.glow,
    this.compact = false,
  });

  final GlassLayoutContext glass;
  final IconData icon;
  final Color accent;

  final Animation<double> scale;
  final Animation<double> rotation;
  final Animation<double> glow;

  final bool compact;

  /// Relief convexe de la bulle.
  static const GlassControlTransform _bubbleTransform =
      GlassControlTransform.convex(
    depth: 5,
    bevel: 3,
  );

  @override
  Widget build(BuildContext context) {
    final double size = glass.size(
      compact ? 64.0 : 96.0,
    );

    final double iconSize = glass.size(
      compact ? 36.0 : 58.0,
    );

    // Fond translucide de la bulle.
    final Color bubbleBackground = accent.withValues(
      alpha: 0.045,
    );

    // Décoration de base conservant la forme circulaire et la bordure.
    final BoxDecoration bubbleBaseDecoration = BoxDecoration(
      shape: BoxShape.circle,
      color: bubbleBackground,
      border: Border.all(
        color: accent.withValues(alpha: 0.16),
        width: 1.0,
      ),
    );

    // Transformation appliquée uniquement à la bulle.
    final BoxDecoration bubbleDecoration = _bubbleTransform.decorate(
      bubbleBaseDecoration,
      accent,
      bubbleBackground,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([
        scale,
        rotation,
        glow,
      ]),
      builder: (BuildContext context, Widget? child) {
        return Transform.rotate(
          angle: rotation.value,
          child: Transform.scale(
            scale: scale.value,
            child: Container(
              width: size,
              height: size,
              decoration: bubbleDecoration,
              child: DecoratedBox(
                // Halo dynamique indépendant de la transformation.
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(
                        alpha: glow.value,
                      ),
                      blurRadius: size * 0.24,
                      spreadRadius: 1.0,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: accent.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}