
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Type d'effet de parallaxe appliqué à un élément du carousel.
enum GlassCarouselParallaxType {
  /// Aucun effet.
  none,

  /// Déplacement horizontal.
  horizontal,

  /// Déplacement vertical.
  vertical,

  /// Déplacement diagonal.
  diagonal,

  /// Déplacement avec effet de profondeur.
  depth,
}

/// Effet de parallaxe visuel du [GlassCarousel].
///
/// Cette classe est volontairement indépendante de la navigation.
///
/// Elle ne connaît ni :
/// - [PageController] ;
/// - autoplay ;
/// - index logique ;
/// - navigation ;
/// - contrôleur externe.
///
/// Elle reçoit uniquement la position visuelle de l'élément.
///
/// ```text
/// -1.0  → page précédente
///  0.0  → page active
/// +1.0  → page suivante
/// ```
///
/// L'effet peut donc être combiné avec :
///
/// - [GlassCarouselAnimation] ;
/// - [GlassCarouselEffects] ;
/// - [GlassControlTransform] ;
/// - les futures extensions visuelles du carousel.
class GlassCarouselParallax {
  const GlassCarouselParallax({
    this.type = GlassCarouselParallaxType.none,
    this.intensity = 0.20,
    this.maxOffset = 32.0,
    this.depthScale = 0.96,
    this.depthOffsetY = 6.0,
    this.alignment = Alignment.center,
  });

  /// Aucun effet de parallaxe.
  static const GlassCarouselParallax none =
      GlassCarouselParallax();

  /// Effet horizontal discret.
  static const GlassCarouselParallax subtle =
      GlassCarouselParallax(
        type: GlassCarouselParallaxType.horizontal,
        intensity: 0.14,
        maxOffset: 20.0,
      );

  /// Effet équilibré recommandé.
  static const GlassCarouselParallax balanced =
      GlassCarouselParallax(
        type: GlassCarouselParallaxType.depth,
        intensity: 0.20,
        maxOffset: 32.0,
        depthScale: 0.96,
        depthOffsetY: 6.0,
      );

  /// Effet plus immersif.
  static const GlassCarouselParallax immersive =
      GlassCarouselParallax(
        type: GlassCarouselParallaxType.depth,
        intensity: 0.32,
        maxOffset: 48.0,
        depthScale: 0.92,
        depthOffsetY: 10.0,
      );

  /// Type de parallaxe.
  final GlassCarouselParallaxType type;

  /// Intensité générale de l'effet.
  ///
  /// La valeur effective est limitée entre `0.0` et `1.0`.
  final double intensity;

  /// Translation maximale de l'élément.
  final double maxOffset;

  /// Échelle minimale utilisée par l'effet de profondeur.
  final double depthScale;

  /// Translation verticale maximale utilisée par l'effet de profondeur.
  final double depthOffsetY;

  /// Point d'ancrage de la transformation.
  final Alignment alignment;

  /// Indique si le parallaxe est réellement actif.
  bool get enabled {
    return type != GlassCarouselParallaxType.none &&
        intensity > 0.0 &&
        maxOffset > 0.0;
  }

  /// Construit l'effet visuel.
  ///
  /// [position] représente la position relative de l'élément :
  ///
  /// ```text
  /// -1.0 → gauche
  ///  0.0 → centre
  /// +1.0 → droite
  /// ```
  Widget build({
    required Widget child,
    required double position,
  }) {
    if (!enabled) {
      return child;
    }

    final double safePosition = position
        .clamp(-1.0, 1.0)
        .toDouble();

    final double safeIntensity = intensity
        .clamp(0.0, 1.0)
        .toDouble();

    final double offset =
        safePosition * maxOffset * safeIntensity;

    switch (type) {
      case GlassCarouselParallaxType.none:
        return child;

      case GlassCarouselParallaxType.horizontal:
        return Transform.translate(
          offset: Offset(
            offset,
            0.0,
          ),
          child: child,
        );

      case GlassCarouselParallaxType.vertical:
        return Transform.translate(
          offset: Offset(
            0.0,
            offset,
          ),
          child: child,
        );

      case GlassCarouselParallaxType.diagonal:
        return Transform.translate(
          offset: Offset(
            offset,
            offset * 0.55,
          ),
          child: child,
        );

      case GlassCarouselParallaxType.depth:
        return _buildDepth(
          child: child,
          position: safePosition,
          offset: offset,
          intensity: safeIntensity,
        );
    }
  }

  Widget _buildDepth({
    required Widget child,
    required double position,
    required double offset,
    required double intensity,
  }) {
    final double distance = position.abs();

    final double minimumScale = depthScale
        .clamp(0.0, 1.0)
        .toDouble();

    final double scale = _lerp(
      1.0,
      minimumScale,
      distance * intensity,
    );

    final double verticalFactor =
        math.sin(distance * math.pi * 0.5);

    final double verticalOffset =
        verticalFactor *
        depthOffsetY *
        intensity *
        position.sign;

    return Transform.translate(
      offset: Offset(
        offset,
        verticalOffset,
      ),
      child: Transform.scale(
        scale: scale,
        alignment: alignment,
        child: child,
      ),
    );
  }

  double _lerp(
    double from,
    double to,
    double value,
  ) {
    final double t = value.clamp(0.0, 1.0).toDouble();

    return from + (to - from) * t;
  }
}

